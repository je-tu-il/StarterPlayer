import Foundation
import Testing
import UIKit
@testable import FingerPick

@MainActor
struct ScoreAndDrawTests {
    @Test func catalogHasStableUniqueIDs() {
        let games = ScoreGame.all
        #expect(games.count >= 100)
        #expect(Set(games.map(\.id)).count == games.count)
        #expect(Set(games.map(\.title)).count == games.count)
        let requested = [
            "belote", "coinche", "tarot", "rami", "uno", "skyjo", "skyjo-action", "flip7", "take6",
            "president", "phase10", "skull-king", "the-crew", "wizard", "cabo", "trio", "five-crowns",
            "canasta", "cribbage", "bridge", "yams", "yahtzee", "farkle", "421", "qwixx", "clever", "encore"
        ]
        #expect(Set(requested).isSubset(of: Set(games.map(\.id))))
    }

    @Test func flipSevenMultiplierDoesNotDoubleBonuses() throws {
        let game = try game("flip7")
        #expect(game.score([30, 4, 1, 1, 0]) == 79)
        #expect(game.score([30, 4, 1, 1, 1]) == 0)
    }

    @Test func skyjoPositiveTieDoublesButNegativeTieDoesNot() throws {
        let game = try game("skyjo")
        #expect(game.score([10, 1], skyjoMinimum: 10, minimumCount: 2) == 20)
        #expect(game.score([10, 1], skyjoMinimum: 10, minimumCount: 1) == 10)
        #expect(game.score([-1, 1], skyjoMinimum: -1, minimumCount: 2) == -1)
    }

    @Test func wizardScoresExactAndMissedBids() throws {
        let game = try game("wizard")
        #expect(game.score([0, 0]) == 20)
        #expect(game.score([3, 3]) == 50)
        #expect(game.score([3, 1]) == -20)
    }

    @Test func diceSheetsApplyTheirBonusesAndPenalties() throws {
        let qwixx = try game("qwixx")
        let clever = try game("clever")
        let encore = try game("encore")
        #expect(qwixx.score([12, 3, 2, 1, 4]) == 68)
        #expect(clever.score([3, 7, 12, 10, 2, 3]) == 40)
        #expect(encore.score([13, 5, 4, 2]) == 12)
    }

    @Test func savedScoresRoundTripWithTheSamePlayerAndRoundIDs() throws {
        let game = try game("wizard")
        let players = makePlayers(2)
        var match = CatalogMatch(players: players)
        match.rounds[0].entries[players[0].id] = [2, 2]
        let data = try JSONEncoder().encode(match)
        let restored = try JSONDecoder().decode(CatalogMatch.self, from: data)
        #expect(restored == match)
        #expect(restored.total(for: players[0], game: game) == 40)
    }

    @Test func fairDrawPrefersThePersonWhoHasNeverStarted() throws {
        let roster = makePlayers(3)
        let ids = roster.map(\.id)
        let history = ids.prefix(2).map { DrawRecord(mode: .random, roster: ids, winner: $0, lines: []) }
        var rng = SystemRandomNumberGenerator()
        let result = try #require(DrawEngine.generate(mode: .fair, roster: roster, history: history,
                                                     teamCount: 2, using: &rng))
        #expect(result.winner == ids[2])
    }

    @Test func rotationFollowsRosterAndWraps() throws {
        let roster = makePlayers(3)
        var history: [DrawRecord] = []
        var rng = SystemRandomNumberGenerator()
        for index in 0..<7 {
            let result = try #require(DrawEngine.generate(mode: .rotation, roster: roster, history: history,
                                                         teamCount: 2, using: &rng))
            #expect(result.winner == roster[index % roster.count].id)
            history.insert(result, at: 0)
        }
    }

    @Test func cardDrawDealsDistinctCardsAndChoosesAPlayer() throws {
        let roster = makePlayers(24)
        var rng = SystemRandomNumberGenerator()
        let result = try #require(DrawEngine.generate(mode: .cards, roster: roster, history: [],
                                                     teamCount: 2, using: &rng))
        let cards = result.lines.dropFirst().map { $0.components(separatedBy: " · ").dropFirst().joined() }
        #expect(Set(cards).count == 24)
        #expect(roster.contains { $0.id == result.winner })
    }

    @Test func teamsDifferByAtMostOne() throws {
        let roster = makePlayers(7)
        var rng = SystemRandomNumberGenerator()
        let result = try #require(DrawEngine.generate(mode: .teams, roster: roster, history: [],
                                                     teamCount: 3, using: &rng))
        let sizes = result.lines.map { $0.components(separatedBy: ", ").count }.sorted()
        #expect(sizes == [2, 2, 3])
        #expect(result.winner == nil)
    }

    private func game(_ id: String) throws -> ScoreGame {
        try #require(ScoreGame.all.first { $0.id == id })
    }

    private func makePlayers(_ count: Int) -> [Player] {
        (0..<count).map { Player(name: "Joueur \($0)", colorHex: AppPalette.hex(at: $0)) }
    }

    @Test func wheelStopsOnTheChosenPlayer() {
        for count in 2...24 {
            var angle = 0.0
            for index in 0..<count {
                for jitter in [-0.35, 0, 0.35] {
                    let end = WheelMath.target(from: angle, index: index, count: count, jitter: jitter)
                    #expect(WheelMath.index(at: end, count: count) == index)
                    #expect(end - angle > 1000)
                    angle = end
                }
            }
        }
    }

    @Test func newPlayersGetAFreeNameAndColor() {
        var players = [Player(name: "Joueur 2", colorHex: AppPalette.hex(at: 0))]
        players.append(.numbered(in: players))
        players.append(.numbered(in: players))
        #expect(players.map(\.name) == ["Joueur 2", "Joueur 1", "Joueur 3"])
        #expect(Set(players.map(\.colorHex)).count == 3)
    }

    @Test func aGameWithScoresIsDetectedBeforeBeingCleared() throws {
        let suite = "fingerpick.tests.saved"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let game = try #require(ScoreGame.all.first { $0.id == "skyjo" })
        let player = Player(name: "Léa", colorHex: "#FFFFFF")
        var match = CatalogMatch(players: [player])
        defaults.set(try JSONEncoder().encode(match), forKey: SavedGame.key(game))
        #expect(!SavedGame.hasScores(game, defaults: defaults))
        match.rounds[0].entries[player.id] = [12, 1]
        defaults.set(try JSONEncoder().encode(match), forKey: SavedGame.key(game))
        #expect(SavedGame.hasScores(game, defaults: defaults))
        SavedGame.clear(game, defaults: defaults)
        #expect(!SavedGame.hasScores(game, defaults: defaults))
    }

    @Test func returningPlayersKeepTheirIdentity() {
        let lea = Player(name: "Léa", colorHex: AppPalette.hex(at: 3))
        var table = Roster.adding("lea", to: [], profiles: [lea])
        #expect(table == [lea])
        table = Roster.adding("LÉA", to: table, profiles: [lea])
        #expect(table.count == 1)
        table = Roster.adding("Tom", to: table, profiles: [lea])
        let group = PlayerGroup(name: "Vendredi", players: table)
        #expect(Roster.group(for: table.reversed(), in: [group]) == group)
        #expect(Roster.group(for: [lea], in: [group]) == nil)
        #expect(Roster.remembering(table, in: [lea]).map(\.name) == ["Léa", "Tom"])
        #expect(Roster.filled([]).count == 2)
    }

    @Test func terraformingCountsAwardsAndTracksThePlanet() throws {
        let mars = try game("terraforming")
        #expect(mars.score([30, 2, 1, 1, 6, 9, 12, 40]) == 30 + 10 + 5 + 2 + 6 + 9 + 12)

        let id = UUID()
        var state = MarsGame()
        state.temperature = -2
        state.oxygen = 7
        state.boards[id] = .init(rating: 20, forests: 0, stock: [3, 0, 0, 9, 4, 1], production: [-5, 1, 0, 2, 1, 0])
        state.plantForest(by: id)
        // L'oxygène passe à 8, ce qui réchauffe à 0 °C, ce qui pose un océan : trois points de terraformation.
        #expect(state.oxygen == 8)
        #expect(state.temperature == 0)
        #expect(state.oceans == 1)
        #expect(state.board(id).rating == 23)
        #expect(state.board(id).forests == 1)
        state.produce(for: [id])
        #expect(state.board(id).stock == [21, 1, 0, 3, 1, 5])
        #expect(state.generation == 2)
    }

    @Test func formulasCountWhatIsOnTheTable() throws {
        #expect(Formulas.science(3, 2, 1, jokers: 0) == 21)
        #expect(Formulas.science(2, 2, 1, jokers: 1) == 26)
        #expect(try game("7w").score([-1, 7, 0, 0, 0, 0, 1, 1, 1, 0]) == 11)
        #expect(try game("akropolis").score([10, 2, 5, 0, 3, 1, 0, 0, 0, 0, 4]) == 27)
        #expect(try game("patchwork").score([20, 1, -4]) == 19)
        #expect(try game("ticket-ride").score([1, 1, 1, 1, 1, 1, 0, 12, -5, 0, 1]) == 56)
        #expect(try game("sushi-go").score([3, 3, 4, 2, 6, 0]) == 33)
        #expect(try game("catan").score([2, 3, 0, 1, 0, 0]) == 10)
        #expect(try game("ark-nova").score([80, -92]) == -12)
        #expect(try game("stone-spirit").score([1, 4, 3, 5, 3, 2]) == 37)
        // Une ferme vide : sept catégories manquantes et deux personnes.
        #expect(try game("agricola").score([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0]) == -1)
        var expedition = Array(repeating: 0, count: 18)
        expedition.replaceSubrange(0..<3, with: [35, 1, 8])
        #expect(try game("lost-cities").score(expedition) == 50)
    }

    @Test func dealsShareThePoints() {
        // Garde faite de 8 avec deux bouts : (25 + 8) × 2.
        let value = DealMath.tarot(points: 49, bouts: 2, multiplier: 2, petit: 0, handful: 0, slam: 0)
        #expect(value == 66)
        #expect(DealMath.tarotShares(value, players: 4, taker: 1, partner: nil) == [-66, 198, -66, -66])
        for partner in 0..<5 { #expect(DealMath.tarotShares(value, players: 5, taker: 2, partner: partner).reduce(0, +) == 0) }
        #expect(DealMath.tarot(points: 40, bouts: 1, multiplier: 1, petit: -1, handful: 20, slam: 0) == -66)

        let won = DealMath.belote(points: 100, belote: 1, melds: (0, 0), pot: 81)
        #expect(won.0 == 201)
        #expect(won.1 == 62)
        let lost = DealMath.belote(points: 70, belote: 0, melds: (0, 0), pot: 0)
        #expect(lost.0 == 0)
        #expect(lost.1 == 162)
        let tie = DealMath.belote(points: 81, belote: 0, melds: (0, 0), pot: 0)
        #expect(tie.1 == 81)
        #expect(tie.pot == 81)
        let made = DealMath.coinche(points: 100, contract: 90, coefficient: 1, belote: 0)
        #expect(made.0 == 190)
        #expect(made.1 == 62)
        let down = DealMath.coinche(points: 80, contract: 110, coefficient: 2, belote: 0)
        #expect(down.0 == 0)
        #expect(down.1 == 380)
    }

    @Test func countersFindTheWinner() throws {
        let ids = [UUID(), UUID()]
        let realms = try #require(DuelGame.tracks["star-realms"])
        var duel = DuelGame()
        #expect(duel.winner(among: ids, in: realms) == nil)
        duel.add(-60, to: ids[0], 0, in: realms)
        #expect(duel.value(ids[0], 0, in: realms) == 0)
        #expect(duel.winner(among: ids, in: realms) == ids[1])
        let tokyo = try #require(DuelGame.tracks["king-tokyo"])
        var fight = DuelGame()
        fight.add(20, to: ids[0], 1, in: tokyo)
        #expect(fight.winner(among: ids, in: tokyo) == ids[0])
    }

    @Test func everyGameHasItsOwnSkin() {
        #expect(ScoreGame.all.filter { !GameSkin.hasOwn($0.id) }.map(\.id).isEmpty)
    }

    @Test func everySkinSymbolExists() {
        for game in ScoreGame.all {
            for symbol in GameSkin.of(game).symbols where symbol != "skull" {
                #expect(UIImage(systemName: symbol) != nil, "\(game.id) : \(symbol)")
            }
        }
        for resource in MarsGame.Resource.allCases { #expect(UIImage(systemName: resource.symbol) != nil) }
    }

    @Test func plainGamesStayReachableBySearchOnly() throws {
        #expect(try game("rami").usesPlainSheet)
        #expect(try !game("skyjo").usesPlainSheet)
        #expect(try game("azul").isFinalTally)
        #expect(try !game("sushi-go").isFinalTally)
    }
}
