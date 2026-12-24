import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Ordre de la table, prénoms au clavier et sauvegarde.
struct PlayersSheet: View {
    @Binding var players: [Player]
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Roster.profilesKey) private var profilesData = Data()
    @FocusState private var typing: Bool
    @State private var name = ""
    @State private var edited: Player?
    @State private var message: String?
    @State private var exporting = false
    @State private var importing = false
    @State private var backup: ScoreBackup?
    @State private var restoring: ScoreBackup?

    var body: some View {
        NavigationStack {
            List {
                Group {
                    Section {
                        TextField("Prénom", text: $name)
                            .focused($typing)
                            .submitLabel(.done)
                            .onSubmit { add(name); name = ""; typing = true }
                            .frame(minHeight: 44)
                        ForEach(suggestions, id: \.self) { suggestion in
                            Button(suggestion) { add(suggestion); name = "" }
                        }
                    }
                    Section("Ordre autour de la table") {
                        ForEach(players) { player in
                            Button { edited = player } label: {
                                HStack(spacing: 12) {
                                    PawnIcon(color: player.color)
                                    Text(player.name).font(.system(.title3, design: .rounded).weight(.bold)).foregroundStyle(Theme.cream)
                                }
                                .frame(minHeight: 44)
                            }
                        }
                        .onMove { players.move(fromOffsets: $0, toOffset: $1) }
                        .onDelete { offsets in players.remove(atOffsets: offsets) }
                    }
                    Section("Sauvegarde") {
                        Button("Exporter joueurs et scores") { backup = ScoreBackup(); exporting = true }
                        Button("Restaurer une sauvegarde") { importing = true }
                    }
                }
                .listRowBackground(Theme.deep)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.felt)
            .navigationTitle("Joueurs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("OK") { finish() } } }
            .sheet(item: $edited) { player in
                PlayerEditSheet(player: player) { updated in
                    if let index = players.firstIndex(where: { $0.id == updated.id }) { players[index] = updated }
                }
            }
            .alert("FingerPick", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(message ?? "") }
            .fileExporter(isPresented: $exporting, document: backup, contentType: .json, defaultFilename: "FingerPick-sauvegarde") { result in
                if case .failure(let error) = result { message = error.localizedDescription }
                backup = nil
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                do { restoring = try ScoreBackup(url: result.get()) } catch { message = "Impossible d'ouvrir ce fichier." }
            }
            .confirmationDialog("Remplacer les joueurs et les scores actuels ?",
                                isPresented: Binding(get: { restoring != nil }, set: { if !$0 { restoring = nil } }), titleVisibility: .visible) {
                Button("Restaurer", role: .destructive) { restoring?.restore(); restoring = nil }
                Button("Annuler", role: .cancel) { restoring = nil }
            }
        }
    }

    private var recent: [String] { (Roster.decode(profilesData) as [Player]).map(\.name) }

    private var suggestions: [String] {
        guard typing || !name.isEmpty else { return [] }
        let free = recent.filter { saved in !players.contains { $0.name.caseInsensitiveCompare(saved) == .orderedSame } }
        let matching = name.isEmpty ? free : free.filter {
            $0.range(of: name, options: [.anchored, .caseInsensitive, .diacriticInsensitive]) != nil
        }
        return Array(matching.prefix(4))
    }

    private func add(_ value: String) {
        let profiles: [Player] = Roster.decode(profilesData)
        players = Roster.adding(value, to: players, profiles: profiles)
        profilesData = Roster.encode(Roster.remembering(players, in: profiles))
    }

    private func finish() {
        if !name.isEmpty { add(name) }
        dismiss()
    }
}
