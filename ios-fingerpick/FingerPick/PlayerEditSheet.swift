import Foundation
import SwiftUI

struct PlayerEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("fingerpick.voiceNames.v1") private var recentNamesData = Data()
    @State var player: Player
    var onSave: (Player) -> Void
    var onDelete: (() -> Void)? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("Nom") {
                    TextField("Prénom", text: $player.name)
                    ForEach(Array(suggestions.prefix(5)), id: \.self) { suggestion in
                        Button(suggestion) { player.name = suggestion }
                    }
                }
                Section("Couleur") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 8)], spacing: 8) {
                        ForEach(AppPalette.colors, id: \.hex) { item in
                            Button {
                                player.colorHex = item.hex
                            } label: {
                                Circle()
                                    .fill(Color(hex: item.hex))
                                    .overlay {
                                        if player.colorHex == item.hex {
                                            Image(systemName: "checkmark").foregroundStyle(.black)
                                        }
                                    }
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(item.name)
                            .accessibilityAddTraits(player.colorHex == item.hex ? .isSelected : [])
                        }
                    }
                }
                if let onDelete {
                    Button("Supprimer ce joueur", role: .destructive) {
                        onDelete()
                        dismiss()
                    }
                }
            }
            .navigationTitle("Modifier le joueur")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        player.name = String(trimmedName.prefix(40))
                        var names = recentNames.filter { $0.caseInsensitiveCompare(player.name) != .orderedSame }
                        names.insert(player.name, at: 0)
                        recentNamesData = (try? JSONEncoder().encode(Array(names.prefix(60)))) ?? recentNamesData
                        onSave(player)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private var trimmedName: String { player.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var recentNames: [String] {
        (try? JSONDecoder().decode([String].self, from: recentNamesData)) ?? []
    }

    private var suggestions: [String] {
        guard !trimmedName.isEmpty else { return [] }
        return recentNames.filter {
            $0.caseInsensitiveCompare(trimmedName) != .orderedSame &&
            $0.range(of: trimmedName, options: [.anchored, .caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
}
