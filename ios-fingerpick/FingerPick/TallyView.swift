import SwiftUI

/// Le décompte final, comme le bloc de score du jeu : une ligne par catégorie, une colonne par joueur.
struct TallyView: View {
    let game: ScoreGame
    let skin: GameSkin
    @Binding var match: CatalogMatch
    let edit: (Player, Int) -> Void

    private let rowHeight: CGFloat = 50

    private var totals: [UUID: Int] {
        Dictionary(uniqueKeysWithValues: match.players.map { ($0.id, match.total(for: $0, game: game)) })
    }

    private var leaders: Set<UUID> {
        let played = match.players.filter { match.rounds[0].entries[$0.id] != nil }
        guard played.count >= 2, let best = played.compactMap({ totals[$0.id] }).max() else { return [] }
        return Set(played.filter { totals[$0.id] == best }.map(\.id))
    }

    var body: some View {
        ScrollView {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Color.clear.frame(height: 78)
                    ForEach(game.fields.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 1) {
                            Text(game.fields[index].title).font(.system(.subheadline, design: skin.design).weight(.bold)).lineLimit(2).minimumScaleFactor(0.7)
                            if let hint = game.fields[index].hint { Text(hint).font(.caption2).opacity(0.8) }
                        }
                        .frame(height: rowHeight)
                    }
                    Text("Total").font(skin.title(20)).frame(height: 62)
                }
                .frame(width: 124, alignment: .leading)
                .padding(.leading, 14)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) { ForEach(match.players) { column($0) } }.padding(.horizontal, 10)
                }
            }
            .foregroundStyle(Theme.cream)
            .padding(.vertical, 14)
            .background(skin.panel.opacity(0.94), in: RoundedRectangle(cornerRadius: 20))
            .padding(12)
            Text(game.instructions).font(.footnote).foregroundStyle(Theme.cream.opacity(0.85)).padding(.horizontal, 24).padding(.bottom, 24)
        }
    }

    private func column(_ player: Player) -> some View {
        let values = match.rounds[0].entries[player.id]
        return VStack(spacing: 0) {
            VStack(spacing: 4) {
                Image(systemName: "crown.fill").foregroundStyle(skin.accent).opacity(leaders.contains(player.id) ? 1 : 0)
                PawnIcon(color: player.color, size: 26)
                Text(player.name).font(skin.title(13)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .frame(height: 78)
            ForEach(game.fields.indices, id: \.self) { index in
                Button { edit(player, index) } label: {
                    Text(values.flatMap { $0.indices.contains(index) ? "\($0[index])" : nil } ?? "·")
                        .font(skin.title(18)).monospacedDigit()
                        .foregroundStyle(Theme.cream)
                        .frame(maxWidth: .infinity)
                        .frame(height: rowHeight - 4)
                        .background(player.color.opacity(index % 2 == 0 ? 0.20 : 0.12), in: RoundedRectangle(cornerRadius: 8))
                        .frame(height: rowHeight)
                }
                .accessibilityLabel("\(player.name), \(game.fields[index].title)")
            }
            Text(game.display(totals[player.id] ?? 0))
                .font(skin.title(24)).monospacedDigit().minimumScaleFactor(0.5)
                .foregroundStyle(leaders.contains(player.id) ? Theme.ink : Theme.cream)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(leaders.contains(player.id) ? skin.accent : Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                .frame(height: 62)
        }
        .frame(width: 74)
    }
}
