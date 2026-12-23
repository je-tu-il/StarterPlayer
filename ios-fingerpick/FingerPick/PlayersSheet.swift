import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Prénoms au clavier ou à la voix. Tout ce qui est rare (groupe, sauvegarde) reste en bas.
struct PlayersSheet: View {
    @Binding var players: [Player]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("fingerpick.voiceNames.v1") private var recentData = Data()
    @AppStorage("fingerpick.voiceGroup.v1") private var groupData = Data()
    @StateObject private var speech = SpeechRecognizerManager()
    @FocusState private var typing: Bool
    @State private var name = ""
    @State private var edited: Player?
    @State private var asking = false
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
                        HStack {
                            TextField("Prénom", text: $name)
                                .focused($typing)
                                .submitLabel(.done)
                                .onSubmit { add(name); name = ""; typing = true }
                            Button(speech.isListening ? "Arrêter" : "Dicter", systemImage: speech.isListening ? "stop.fill" : "mic.fill", action: microphone)
                                .buttonStyle(.borderless)
                                .disabled(asking)
                        }
                        .frame(minHeight: 44)
                        if speech.isListening { Text("Dites vos prénoms, l'un après l'autre.") }
                        if let error = speech.errorMessage { Text(error) }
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
                        .onDelete { offsets in if players.count - offsets.count >= 2 { players.remove(atOffsets: offsets) } }
                    }
                    Section {
                        Button("Garder ce groupe") { groupData = (try? JSONEncoder().encode(players)) ?? groupData; message = "Groupe gardé." }
                        if let group { Button("Reprendre \(group.map(\.name).joined(separator: ", "))") { players = group } }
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
        .onChange(of: typing) { if typing { speech.stopListening() } }
        .onChange(of: scenePhase) { if scenePhase != .active { speech.stopListening() } }
        .onDisappear { speech.stopListening() }
    }

    private var group: [Player]? {
        guard let saved = try? JSONDecoder().decode([Player].self, from: groupData), saved.count >= 2, saved != players else { return nil }
        return saved
    }

    private var recent: [String] { (try? JSONDecoder().decode([String].self, from: recentData)) ?? [] }

    private var suggestions: [String] {
        guard typing || !name.isEmpty else { return [] }
        let free = recent.filter { saved in !players.contains { $0.name.caseInsensitiveCompare(saved) == .orderedSame } }
        let matching = name.isEmpty ? free : free.filter {
            $0.range(of: name, options: [.anchored, .caseInsensitive, .diacriticInsensitive]) != nil
        }
        return Array(matching.prefix(4))
    }

    /// Un vrai prénom remplace d'abord un « Joueur 3 » avant d'agrandir la table.
    private func add(_ value: String) {
        let clean = String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !clean.isEmpty, !players.contains(where: { $0.name.caseInsensitiveCompare(clean) == .orderedSame }) else { return }
        if let index = players.firstIndex(where: { $0.name.hasPrefix("Joueur ") }) {
            players[index].name = clean
        } else if players.count < 24 {
            var player = Player.numbered(in: players)
            player.name = clean
            players.append(player)
        }
        let names = [clean] + recent.filter { $0.caseInsensitiveCompare(clean) != .orderedSame }
        recentData = (try? JSONEncoder().encode(Array(names.prefix(60)))) ?? recentData
    }

    private func finish() {
        if !name.isEmpty { add(name) }
        dismiss()
    }

    private func microphone() {
        if speech.isListening { speech.stopListening(); return }
        typing = false
        asking = true
        Task { @MainActor in
            defer { asking = false }
            let granted = await speech.requestAuthorization()
            guard scenePhase == .active, !typing else { return }
            if granted { speech.startListening(contextualNames: recent, onNameDetected: add) }
            else { message = "Autorise le microphone et la reconnaissance vocale dans Réglages, ou tape les prénoms." }
        }
    }
}
