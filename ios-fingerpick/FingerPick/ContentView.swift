import Foundation
import SwiftUI

struct ContentView: View {
    @AppStorage("fingerpick.roster.v1") private var savedRoster = Data()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var screen = AppScreen.start
    @State private var players: [Player]

    init() {
        let data = UserDefaults.standard.data(forKey: "fingerpick.roster.v1") ?? Data()
        var roster = (try? JSONDecoder().decode([Player].self, from: data)) ?? []
        let wanted = roster.isEmpty ? 4 : 2
        while roster.count < wanted { roster.append(.numbered(in: roster)) }
        _players = State(initialValue: roster)
    }

    var body: some View {
        ZStack {
            Theme.felt.ignoresSafeArea()
            switch screen {
            case .start:
                StartView(screen: $screen, players: $players)
            case .gameSelection:
                GamesView(screen: $screen, players: $players)
            case .order(let id):
                if let game = ScoreGame.all.first(where: { $0.id == id }) {
                    OrderView(game: game, screen: $screen, players: $players)
                }
            case .catalog(let id):
                if let game = ScoreGame.all.first(where: { $0.id == id }) {
                    NavigationStack {
                        CatalogScoreView(game: game, players: game.roster(from: players))
                            .toolbar {
                                ToolbarItem(placement: .topBarLeading) {
                                    Button("Jeux", systemImage: "chevron.left") { screen = .gameSelection }
                                }
                            }
                    }
                }
            case .yams, .yahtzee:
                YamsView(currentScreen: $screen, players: $players, usesYahtzeeBonus: screen == .yahtzee)
                    .id(screen)
            case .skullKing:
                SkullKingView(currentScreen: $screen, players: $players)
            case .basicScoreSheet:
                BasicScoreSheetView(currentScreen: $screen, players: $players)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: screen)
        .onChange(of: savedRoster) {
            guard let restored = try? JSONDecoder().decode([Player].self, from: savedRoster) else { return }
            if restored != players, restored.count >= 2 { players = restored }
        }
        .onChange(of: players) {
            if let data = try? JSONEncoder().encode(players) { savedRoster = data }
        }
    }
}
