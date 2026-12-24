import Foundation
import SwiftUI

/// Les jeux, présentés comme des boîtes sur une étagère. Les derniers joués viennent d'abord.
struct GamesView: View {
    @Binding var screen: AppScreen
    @Binding var players: [Player]
    @AppStorage("fingerpick.recentGames.v1") private var recentIDs = ""
    @State private var query = ""

    private static let popular = ["skyjo", "uno", "belote", "skull-king", "yams", "tarot", "take6", "catan"]
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    if query.isEmpty {
                        shelf(recentIDs.isEmpty ? "Les classiques" : "Vos derniers jeux", games: first, removable: !recentIDs.isEmpty)
                        shelf("Modèles simples", games: ScoreGame.models,
                              note: "Beaucoup de jeux se comptent pareil. Cherche le nom du tien : il ouvre la bonne feuille.")
                        ForEach(ScoreCategory.allCases, id: \.self) { category in
                            shelf(category.rawValue, games: sorted.filter { $0.category == category && !$0.usesPlainSheet })
                        }
                    } else if found.isEmpty {
                        Text("« \(query) » n'est pas encore connu.").font(Theme.title(20)).foregroundStyle(Theme.cream).padding(.top, 20)
                        shelf("Prends un modèle", games: ScoreGame.models)
                    } else {
                        shelf("", games: found)
                    }
                }
                .padding(16)
            }
            .background(Theme.felt)
            .onAppear { players = Roster.filled(players) }
            .navigationTitle("On joue à quoi ?")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Rechercher un jeu")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Tirage", systemImage: "chevron.left") { screen = .start }
                }
            }
        }
    }

    private var sorted: [ScoreGame] {
        ScoreGame.all.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    private var first: [ScoreGame] {
        let ids = recentIDs.isEmpty ? Self.popular : recentIDs.split(separator: ",").map(String.init)
        return ids.compactMap { id in ScoreGame.all.first { $0.id == id } }
    }

    private var found: [ScoreGame] {
        let terms = query.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
        return sorted.filter { game in
            let searchable = (game.title + " " + game.id).filter { $0.isLetter || $0.isNumber }
            return terms.allSatisfy { searchable.localizedStandardContains(String($0)) }
        }
    }

    @ViewBuilder private func shelf(_ title: String, games: [ScoreGame], removable: Bool = false, note: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !title.isEmpty { Text(title).font(Theme.title(22)).foregroundStyle(Theme.cream) }
            if let note { Text(note).font(.system(.subheadline, design: .rounded)).foregroundStyle(Theme.cream.opacity(0.85)) }
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(games) { game in
                    Button { open(game) } label: { GameBox(game: game) }
                        .buttonStyle(.plain)
                        .overlay(alignment: .topTrailing) {
                            if removable {
                                Button { forget(game) } label: {
                                    Image(systemName: "xmark").font(.caption.weight(.black)).foregroundStyle(Theme.cream).frame(width: 44, height: 44)
                                }
                                .accessibilityLabel("Retirer \(game.title) des derniers jeux")
                            }
                        }
                }
            }
        }
    }

    private func forget(_ game: ScoreGame) {
        withAnimation { recentIDs = recentIDs.split(separator: ",").map(String.init).filter { $0 != game.id }.joined(separator: ",") }
    }

    private func open(_ game: ScoreGame) {
        let others = recentIDs.split(separator: ",").map(String.init).filter { $0 != game.id }
        recentIDs = ([game.id] + others).prefix(6).joined(separator: ",")
        screen = game.asksOrder ? .order(game.id) : .catalog(game.id)
    }
}

private struct GameBox: View {
    let game: ScoreGame

    private var skin: GameSkin { .of(game) }

    var body: some View {
        VStack(alignment: .leading) {
            SkinSymbol(name: skin.symbols[0], size: 30).foregroundStyle(skin.accent)
            Spacer(minLength: 8)
            Text(game.title).font(skin.title(19)).lineLimit(2).minimumScaleFactor(0.75).multilineTextAlignment(.leading)
        }
        .foregroundStyle(Theme.cream)
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
        .background(alignment: .bottomTrailing) {
            SkinSymbol(name: skin.symbols[skin.symbols.count - 1], size: 92).foregroundStyle(skin.accent.opacity(0.16)).offset(x: 18, y: 18)
        }
        .background(MotifShape(motif: skin.motif).stroke(skin.accent.opacity(0.13), lineWidth: 1.5))
        .background(skin.table)
        .overlay(alignment: .bottom) { Rectangle().fill(skin.accent).frame(height: 5) }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(game.title)
    }
}

/// Dernière étape : l'ordre des joueurs, déjà rempli par le tirage. Un toucher suffit pour commencer.
struct OrderView: View {
    let game: ScoreGame
    @Binding var screen: AppScreen
    @Binding var players: [Player]
    @State private var ongoing = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    Section {
                        ForEach(players) { player in
                            HStack(spacing: 12) {
                                PawnIcon(color: player.color, size: 34)
                                Text(player.name).font(Theme.title(20)).foregroundStyle(Theme.cream)
                                Spacer()
                                if player.id == players.first?.id {
                                    Text("Commence").font(.system(.subheadline, design: .rounded).weight(.bold)).foregroundStyle(Theme.gold)
                                }
                            }
                            .frame(minHeight: 48)
                            .contentShape(Rectangle())
                            .onTapGesture { start(with: player) }
                            .accessibilityElement(children: .combine)
                            .accessibilityAddTraits(.isButton)
                        }
                        .onMove { players.move(fromOffsets: $0, toOffset: $1) }
                    } header: {
                        Text("Touche qui commence, ou glisse pour changer l'ordre.")
                            .font(.system(.body, design: .rounded))
                            .foregroundStyle(Theme.cream)
                            .textCase(nil)
                    }
                    .listRowBackground(Theme.deep)
                }
                .scrollContentBackground(.hidden)
                .environment(\.editMode, .constant(.active))
                VStack(spacing: 8) {
                    if ongoing {
                        Button("Reprendre la partie", action: go).buttonStyle(TokenButton())
                        Button("Nouvelle partie, effacer les scores") { SavedGame.clear(game); go() }
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(Theme.cream)
                            .frame(maxWidth: .infinity, minHeight: 48)
                    } else {
                        Button("C'est parti") { SavedGame.clear(game); go() }.buttonStyle(TokenButton())
                    }
                }
                .padding(16)
            }
            .background(Theme.felt)
            .navigationTitle(game.title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Jeux", systemImage: "chevron.left") { screen = .gameSelection }
                }
            }
        }
        .onAppear { ongoing = SavedGame.hasScores(game) }
    }

    private func start(with player: Player) {
        guard let index = players.firstIndex(of: player) else { return }
        withAnimation { players = Array(players[index...] + players[..<index]) }
    }

    private func go() {
        switch game.rule {
        case .skull: screen = .skullKing
        case .yams: screen = game.id == "yahtzee" ? .yahtzee : .yams
        default: screen = .catalog(game.id)
        }
    }
}

/// Dit si une partie contient déjà des scores, pour ne jamais les effacer sans le dire.
enum SavedGame {
    static func key(_ game: ScoreGame) -> String {
        switch game.rule {
        case .skull: "fingerpick.skull.v1"
        case .yams: game.id == "yahtzee" ? "fingerpick.yahtzee.v1" : "fingerpick.yams.v1"
        default: Formulas.storageKey(game.id)
        }
    }

    static func hasScores(_ game: ScoreGame, defaults: UserDefaults = .standard) -> Bool {
        if defaults.data(forKey: DuelGame.key(game.id)) != nil { return true }
        if game.id == "terraforming", defaults.data(forKey: MarsView.key) != nil { return true }
        guard let data = defaults.data(forKey: key(game)), !data.isEmpty else { return false }
        switch game.rule {
        case .yams:
            let saved = try? JSONDecoder().decode(YamsView.Snapshot.self, from: data)
            return saved?.sheets.values.contains { !$0.scores.isEmpty } ?? false
        case .skull:
            let saved = try? JSONDecoder().decode(SkullKingView.Snapshot.self, from: data)
            return saved?.sheets.values.contains { $0.rounds.values.contains { $0.bet != nil || $0.tricks != nil } } ?? false
        default:
            let saved = try? JSONDecoder().decode(CatalogMatch.self, from: data)
            return saved?.rounds.contains { !$0.entries.isEmpty } ?? false
        }
    }

    static func clear(_ game: ScoreGame, defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key(game))
        defaults.removeObject(forKey: DuelGame.key(game.id))
        defaults.removeObject(forKey: CatalogScoreView.potKey)
        if game.id == "terraforming" { defaults.removeObject(forKey: MarsView.key) }
    }
}

extension ScoreGame {
    var isTeamGame: Bool {
        ["belote", "coinche", "bridge", "canasta", "spades", "euchre", "sueca", "tute", "whist"].contains(id)
    }

    /// Les équipes et les scores communs n'ont pas besoin d'un ordre de joueurs.
    var asksOrder: Bool { !isTeamGame && !rule.isSingle }

    func roster(from players: [Player]) -> [Player] {
        guard isTeamGame else { return players }
        return (0..<2).map { index in
            Player(id: UUID(uuidString: "E9C06B0D-3A02-46A7-BE65-FD815ADFE80\(index)") ?? UUID(),
                   name: "Équipe \(index + 1)", colorHex: AppPalette.hex(at: index))
        }
    }
}
