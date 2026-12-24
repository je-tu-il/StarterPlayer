import SwiftUI

/// Les compteurs qu'on garde sous les yeux pendant la partie : autorité, vie, victoire.
struct DuelGame: Codable, Equatable {
    struct Track {
        let name: String
        let symbol: String
        let start: Int
        let limit: ClosedRange<Int>
    }

    static let tracks: [String: [Track]] = [
        "star-realms": [Track(name: "Autorité", symbol: "shield.fill", start: 50, limit: 0...300)],
        "hero-realms": [Track(name: "Santé", symbol: "heart.fill", start: 50, limit: 0...300)],
        "king-tokyo": [Track(name: "Vie", symbol: "heart.fill", start: 10, limit: 0...12),
                       Track(name: "Victoire", symbol: "star.fill", start: 0, limit: 0...20),
                       Track(name: "Énergie", symbol: "bolt.fill", start: 0, limit: 0...99)],
    ]
    static func key(_ id: String) -> String { "fingerpick.duel.v1.\(id)" }

    var values: [UUID: [Int]] = [:]

    func value(_ player: UUID, _ index: Int, in tracks: [Track]) -> Int {
        guard let saved = values[player], saved.indices.contains(index) else { return tracks[index].start }
        return saved[index]
    }

    mutating func add(_ delta: Int, to player: UUID, _ index: Int, in tracks: [Track]) {
        var current = tracks.indices.map { value(player, $0, in: tracks) }
        current[index] = min(tracks[index].limit.upperBound, max(tracks[index].limit.lowerBound, current[index] + delta))
        values[player] = current
    }

    /// Le dernier debout, ou le premier à 20 étoiles pour King of Tokyo.
    func winner(among players: [UUID], in tracks: [Track]) -> UUID? {
        if tracks.count > 1, let star = players.first(where: { value($0, 1, in: tracks) >= 20 && value($0, 0, in: tracks) > 0 }) { return star }
        let alive = players.filter { value($0, 0, in: tracks) > 0 }
        return players.count > 1 && alive.count == 1 ? alive[0] : nil
    }
}

struct DuelView: View {
    let game: ScoreGame
    let players: [Player]
    let skin: GameSkin
    let onWin: (Player) -> Void
    @AppStorage private var saved: Data
    @State private var duel = DuelGame()

    init(game: ScoreGame, players: [Player], skin: GameSkin, onWin: @escaping (Player) -> Void) {
        self.game = game
        self.players = players
        self.skin = skin
        self.onWin = onWin
        _saved = AppStorage(wrappedValue: Data(), DuelGame.key(game.id))
    }

    private var tracks: [DuelGame.Track] { DuelGame.tracks[game.id] ?? [] }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if let id = duel.winner(among: players.map(\.id), in: tracks), let winner = players.first(where: { $0.id == id }) {
                    Button("Victoire de \(winner.name) : la noter et rejouer") { onWin(winner); duel = DuelGame() }
                        .buttonStyle(TokenButton(fill: skin.accent))
                }
                ForEach(players) { card($0) }
                Button("Remettre les compteurs au départ", systemImage: "arrow.counterclockwise") { duel = DuelGame() }
                    .font(.footnote.weight(.semibold)).foregroundStyle(Theme.cream).frame(minHeight: 44)
                Text("Un appui change de 1, un appui long de 5.").font(.footnote).foregroundStyle(Theme.cream.opacity(0.85))
            }
            .padding(16)
        }
        .onAppear { if let restored = try? JSONDecoder().decode(DuelGame.self, from: saved) { duel = restored } }
        .onChange(of: duel) { if let data = try? JSONEncoder().encode(duel) { saved = data } }
        .sensoryFeedback(.impact, trigger: duel)
    }

    private func card(_ player: Player) -> some View {
        let out = duel.value(player.id, 0, in: tracks) == 0
        return VStack(spacing: 10) {
            HStack(spacing: 8) {
                PawnIcon(color: player.color, size: 26)
                Text(player.name).font(skin.title(18))
                Spacer()
                if out { Text("Hors jeu").font(skin.title(14)) }
            }
            ForEach(tracks.indices, id: \.self) { index in
                let value = duel.value(player.id, index, in: tracks)
                HStack {
                    button("minus", "Baisser", player, index, value, -1)
                    Spacer()
                    VStack(spacing: 0) {
                        Text("\(value)").font(skin.title(index == 0 ? 52 : 30)).monospacedDigit().contentTransition(.numericText())
                        Label(tracks[index].name, systemImage: tracks[index].symbol).font(.caption).foregroundStyle(skin.accent)
                    }
                    Spacer()
                    button("plus", "Augmenter", player, index, value, 1)
                }
            }
        }
        .foregroundStyle(Theme.cream)
        .padding(14)
        .background(skin.panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(alignment: .leading) { Capsule().fill(player.color).frame(width: 5).padding(.vertical, 14) }
        .opacity(out ? 0.55 : 1)
    }

    private func button(_ symbol: String, _ verb: String, _ player: Player, _ index: Int, _ value: Int, _ sign: Int) -> some View {
        Image(systemName: symbol)
            .font(.title2.weight(.black))
            .frame(width: 68, height: 56)
            .background(Color.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 14))
            .contentShape(Rectangle())
            .onTapGesture { duel.add(sign, to: player.id, index, in: tracks) }
            .onLongPressGesture { duel.add(sign * 5, to: player.id, index, in: tracks) }
            .accessibilityElement()
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel("\(verb) \(tracks[index].name) de \(player.name), \(value)")
    }
}
