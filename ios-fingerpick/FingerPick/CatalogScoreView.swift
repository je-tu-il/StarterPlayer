import Foundation
import SwiftUI

struct CatalogRound: Identifiable, Codable, Equatable {
    var id = UUID()
    var entries: [UUID: [Int]] = [:]
}

struct CatalogMatch: Codable, Equatable {
    var players: [Player]
    var rounds = [CatalogRound()]

    func canScore(_ round: CatalogRound, for game: ScoreGame) -> Bool {
        if game.rule == .skyjo {
            let values = players.compactMap { round.entries[$0.id] }
            return values.count == players.count && values.filter { $0.last == 1 }.count == 1
        }
        return true
    }

    func points(in round: CatalogRound, for player: Player, game: ScoreGame) -> Int? {
        guard let values = round.entries[player.id], canScore(round, for: game) else { return nil }
        if game.rule == .skyjo {
            let scores = players.compactMap { round.entries[$0.id]?.first }
            let minimum = scores.min()
            return game.score(values, skyjoMinimum: minimum, minimumCount: scores.filter { $0 == minimum }.count)
        }
        return game.score(values)
    }

    func total(for player: Player, game: ScoreGame) -> Int {
        rounds.compactMap { points(in: $0, for: player, game: game) }.reduce(0, +)
    }

    func phases(for player: Player) -> Int {
        min(10, rounds.compactMap { $0.entries[player.id]?.first }.reduce(0, +))
    }
}

struct CatalogScoreView: View {
    let game: ScoreGame
    let roster: [Player]
    @AppStorage private var saved: Data
    @State private var match: CatalogMatch
    @State private var selectedCell: Cell?
    @State private var confirmReset = false
    @State private var storageError = false
    @State private var tallying = false
    @State private var resets = 0
    @State private var dealing = false
    @AppStorage(CatalogScoreView.potKey) private var pot = 0
    static let potKey = "fingerpick.belote.pot.v1"

    init(game: ScoreGame, players: [Player]) {
        self.game = game
        roster = game.rule.isSingle ? [
            Player(name: "Équipe", colorHex: AppPalette.hex(at: 0))
        ] : players
        let storage = AppStorage(wrappedValue: Data(), Formulas.storageKey(game.id))
        _saved = storage
        _match = State(initialValue: (try? JSONDecoder().decode(CatalogMatch.self, from: storage.wrappedValue))
            ?? CatalogMatch(players: roster))
    }

    private var skin: GameSkin { .of(game) }

    var body: some View {
        content
        .background(SkinBackground(skin: skin))
        .toolbarBackground(skin.panel, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .navigationTitle(game.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Menu {
                Button("Nouvelle partie", systemImage: "arrow.counterclockwise", role: .destructive) {
                    confirmReset = true
                }
            } label: {
                Label("Options", systemImage: "ellipsis.circle")
            }
        }
        .confirmationDialog("Effacer les scores de cette partie ?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Nouvelle partie", role: .destructive) {
                SavedGame.clear(game)
                match = CatalogMatch(players: roster)
                resets += 1
            }
        }
        .sheet(item: $selectedCell) { cell in
            ScoreEntryView(title: cell.player.name, fields: game.fields, values: cell.values, focus: cell.field) { values in
                guard let index = match.rounds.firstIndex(where: { $0.id == cell.roundID }) else { return }
                match.rounds[index].entries[cell.player.id] = values
            }
        }
        .sheet(isPresented: $dealing) {
            DealSheet(game: game, skin: skin, players: match.players, pot: game.id == "belote" ? pot : 0) { scores, left in
                if game.id == "belote" { pot = left }
                add(Dictionary(uniqueKeysWithValues: zip(match.players.map(\.id), scores.map { [$0] + Array(repeating: 0, count: game.fields.count - 1) })))
            }
        }
        .onChange(of: match) {
            do { saved = try JSONEncoder().encode(match) }
            catch { storageError = true }
        }
        .alert("La sauvegarde a échoué", isPresented: $storageError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Les scores sont encore affichés. Réessayez après une modification.")
        }
    }

    @ViewBuilder private var content: some View {
        if game.id == "terraforming" {
            VStack(spacing: 0) {
                Picker("Affichage", selection: $tallying) {
                    Text("Partie en cours").tag(false)
                    Text("Décompte final").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 10)
                if tallying { tally } else { MarsView(players: match.players, skin: skin).id(resets) }
            }
            .onChange(of: tallying) { if tallying { importMars() } }
        } else if DuelGame.tracks[game.id] != nil {
            VStack(spacing: 0) {
                Picker("Affichage", selection: $tallying) {
                    Text("Partie en cours").tag(false)
                    Text("Victoires").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 10)
                if tallying { rounds } else {
                    DuelView(game: game, players: match.players, skin: skin) { winner in
                        add(Dictionary(uniqueKeysWithValues: match.players.map { ($0.id, [$0.id == winner.id ? 1 : 0]) }))
                    }
                    .id(resets)
                }
            }
        } else if game.isFinalTally && match.rounds.count == 1 {
            tally
        } else {
            rounds
        }
    }

    /// Remplit la manche vide qui attend, sinon en ajoute une.
    private func add(_ entries: [UUID: [Int]]) {
        if match.rounds.last?.entries.isEmpty != true { match.rounds.append(CatalogRound()) }
        match.rounds[match.rounds.count - 1].entries = entries
    }

    private var tally: some View {
        TallyView(game: game, skin: skin, match: $match) { player, field in
            let values = match.rounds[0].entries[player.id]
            selectedCell = Cell(roundID: match.rounds[0].id, player: player,
                                values: values?.count == game.fields.count ? values : nil, field: field)
        }
    }

    /// Le niveau de terraformation, les forêts et les M€ suivis pendant la partie arrivent déjà remplis.
    private func importMars() {
        guard let data = UserDefaults.standard.data(forKey: MarsView.key),
              let mars = try? JSONDecoder().decode(MarsGame.self, from: data) else { return }
        for player in match.players {
            guard let board = mars.boards[player.id] else { continue }
            var values = match.rounds[0].entries[player.id] ?? []
            if values.count != game.fields.count { values = Array(repeating: 0, count: game.fields.count) }
            values[0] = min(200, board.rating)
            values[4] = min(100, board.forests)
            values[7] = min(1000, board.stock[0])
            match.rounds[0].entries[player.id] = values
        }
    }

    private var rounds: some View {
        List {
            Group {
            Section {
                Text(game.instructions)
                if let target = game.target {
                    let reached = match.players.contains {
                        game.rule == .phase ? match.phases(for: $0) >= target : match.total(for: $0, game: game) >= target
                    }
                    Label(reached ? "Seuil atteint : \(target)" : "Seuil : \(target)",
                          systemImage: reached ? "flag.checkered" : "flag")
                }
            } header: {
                Text("Décompte")
            }

            if DealSheet.supports(game, players: match.players.count) {
                Button { dealing = true } label: {
                    Label("Nouvelle donne, points calculés", systemImage: "plus.circle.fill").font(skin.title(18)).foregroundStyle(skin.accent)
                }
                .disabled(match.rounds.count >= 500)
            }

            Section(game.rule.isSingle ? "Bilan" : "Classement provisoire") {
                ForEach(rankedPlayers) { player in
                    LabeledContent {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(game.display(match.total(for: player, game: game)))
                                .font(skin.title(22))
                                .foregroundStyle(player.id == rankedPlayers.first?.id && hasScores ? skin.accent : Theme.cream)
                                .monospacedDigit()
                            if game.rule == .phase {
                                Text("\(match.phases(for: player)) / 10 phases")
                                    .font(.caption)
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            PawnIcon(color: player.color, size: 26)
                            Text(player.name).font(skin.title(18))
                            if player.id == rankedPlayers.first?.id && hasScores && !game.rule.isSingle {
                                Image(systemName: "crown.fill").foregroundStyle(skin.accent).accessibilityLabel("En tête")
                            }
                        }
                    }
                }
            }

            ForEach(Array(match.rounds.enumerated()), id: \.element.id) { index, round in
                Section {
                    ForEach(match.players) { player in
                        Button {
                            selectedCell = Cell(roundID: round.id, player: player, values: round.entries[player.id])
                        } label: {
                            LabeledContent(player.name) {
                                if let score = match.points(in: round, for: player, game: game) {
                                    Text(game.display(score)).monospacedDigit()
                                } else {
                                    Text(round.entries[player.id] == nil ? "Saisir" : "Modifier")
                                }
                            }
                        }
                        .accessibilityHint("Modifie la saisie de ce joueur")
                    }
                    if !round.entries.isEmpty && !match.canScore(round, for: game) {
                        Label("Renseignez tous les joueurs et indiquez une seule clôture.",
                              systemImage: "info.circle")
                            .foregroundStyle(.secondary)
                    }
                    if round.entries.isEmpty && match.rounds.count > 1 {
                        Button("Supprimer cette ligne", role: .destructive) {
                            match.rounds.removeAll { $0.id == round.id }
                        }
                    }
                } header: {
                    Text(game.id == "the-crew" ? "Mission \(index + 1)" : "Manche \(index + 1)")
                }
            }

            Button {
                match.rounds.append(CatalogRound())
            } label: {
                Label(game.id == "the-crew" ? "Ajouter une mission" : "Ajouter une manche", systemImage: "plus")
            }
            .disabled(match.rounds.last?.entries.isEmpty == true || match.rounds.count >= 500)
            }
            .listRowBackground(skin.panel.opacity(0.94))
            .foregroundStyle(Theme.cream)
        }
        .scrollContentBackground(.hidden)
        .fontDesign(skin.design)
        .tint(skin.accent)
    }

    private var hasScores: Bool { match.rounds.contains { !$0.entries.isEmpty } }

    private var rankedPlayers: [Player] {
        match.players.sorted { first, second in
            if game.rule == .phase {
                let firstPhases = match.phases(for: first)
                let secondPhases = match.phases(for: second)
                if firstPhases != secondPhases { return firstPhases > secondPhases }
            }
            let firstScore = match.total(for: first, game: game)
            let secondScore = match.total(for: second, game: game)
            if firstScore == secondScore && game.rule == .encore {
                return encoreJokers(for: first) > encoreJokers(for: second)
            }
            return game.rule.lowestWins || game.rule == .phase ? firstScore < secondScore : firstScore > secondScore
        }
    }

    private func encoreJokers(for player: Player) -> Int {
        match.rounds.compactMap { $0.entries[player.id]?.last }.reduce(0, +)
    }

    private struct Cell: Identifiable {
        let id = UUID()
        let roundID: UUID
        let player: Player
        let values: [Int]?
        var field: Int?
    }
}

private struct ScoreEntryView: View {
    let title: String
    let fields: [ScoreField]
    let hadEntry: Bool
    let onSave: ([Int]?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var input: [String]
    @FocusState private var focused: Int?
    private let focus: Int?

    init(title: String, fields: [ScoreField], values: [Int]?, focus: Int? = nil, onSave: @escaping ([Int]?) -> Void) {
        self.title = title
        self.fields = fields
        hadEntry = values != nil
        self.focus = focus
        self.onSave = onSave
        _input = State(initialValue: fields.indices.map { index in
            guard let values, values.indices.contains(index) else { return "" }
            return String(fields[index].isPenalty ? abs(values[index]) : values[index])
        })
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(fields.indices, id: \.self) { index in
                    let field = fields[index]
                    if field.range == 0...1 {
                        Toggle(field.title, isOn: Binding(
                            get: { input[index] == "1" },
                            set: { input[index] = $0 ? "1" : "0" }
                        ))
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            LabeledContent {
                                TextField(field.title, text: $input[index], prompt: Text(String(max(0, field.range.lowerBound))))
                                    .keyboardType(field.range.lowerBound < 0 && !field.isPenalty ? .numbersAndPunctuation : .numberPad)
                                    .multilineTextAlignment(.trailing)
                                    .font(.title3.weight(.bold))
                                    .focused($focused, equals: index)
                            } label: {
                                Text(field.title)
                                if field.isPenalty { Text("retranché du total") } else if let hint = field.hint { Text(hint) }
                            }
                            if !input[index].isEmpty && value(at: index) == nil {
                                Text("Saisissez une valeur entre \(field.range.lowerBound) et \(field.range.upperBound).")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                }
                if hadEntry {
                    Button("Effacer cette saisie", role: .destructive) {
                        onSave(nil)
                        dismiss()
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Suivant") {
                        let next = ((focused ?? -1) + 1..<max(fields.count, (focused ?? -1) + 1)).first { fields[$0].range != 0...1 }
                        focused = next
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        onSave(fields.indices.compactMap { value(at: $0) })
                        dismiss()
                    }
                    .disabled(fields.indices.contains { value(at: $0) == nil })
                }
            }
            .onAppear { focused = focus ?? fields.indices.first { fields[$0].range != 0...1 } }
        }
    }

    private func value(at index: Int) -> Int? {
        let range = fields[index].range
        let fallback = max(0, range.lowerBound)
        let normalized = input[index].trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "−", with: "-")
        guard let typed = normalized.isEmpty ? fallback : Int(normalized) else { return nil }
        let value = fields[index].isPenalty ? -abs(typed) : typed
        return range.contains(value) ? value : nil
    }
}
