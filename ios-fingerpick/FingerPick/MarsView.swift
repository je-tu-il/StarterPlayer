import Foundation
import SwiftUI

/// L'état d'une partie de Terraforming Mars : la planète et le plateau de chaque compagnie.
struct MarsGame: Codable, Equatable {
    enum Resource: Int, CaseIterable, Codable {
        case credits, steel, titanium, plants, energy, heat

        var name: String { ["M€", "Acier", "Titane", "Plantes", "Énergie", "Chaleur"][rawValue] }
        var symbol: String { ["eurosign.circle.fill", "hammer.fill", "star.fill", "leaf.fill", "bolt.fill", "thermometer.high"][rawValue] }
        var hex: String { ["#F4C542", "#C98B5B", "#B9BEC9", "#7CC36A", "#C58BEB", "#FF7A4D"][rawValue] }
        var minimumProduction: Int { self == .credits ? -5 : 0 }
    }

    struct Board: Codable, Equatable {
        var rating = 20
        var forests = 0
        var stock = [0, 0, 0, 0, 0, 0]
        var production = [0, 0, 0, 0, 0, 0]
    }

    var generation = 1
    var temperature = -30
    var oxygen = 0
    var oceans = 0
    var boards: [UUID: Board] = [:]

    var isFinished: Bool { temperature >= 8 && oxygen >= 14 && oceans >= 9 }

    func board(_ id: UUID) -> Board { boards[id] ?? Board() }

    /// Un cran de plus sur la planète donne un point de terraformation, et parfois un bonus en chaîne.
    mutating func heatUp(by id: UUID) {
        guard temperature < 8 else { return }
        temperature += 2
        boards[id, default: Board()].rating += 1
        if temperature == -24 || temperature == -20 { boards[id, default: Board()].production[Resource.heat.rawValue] += 1 }
        if temperature == 0 { placeOcean(by: id) }
    }

    mutating func addOxygen(by id: UUID) {
        guard oxygen < 14 else { return }
        oxygen += 1
        boards[id, default: Board()].rating += 1
        if oxygen == 8 { heatUp(by: id) }
    }

    mutating func placeOcean(by id: UUID) {
        guard oceans < 9 else { return }
        oceans += 1
        boards[id, default: Board()].rating += 1
    }

    mutating func plantForest(by id: UUID) {
        guard board(id).stock[Resource.plants.rawValue] >= 8 else { return }
        boards[id, default: Board()].stock[Resource.plants.rawValue] -= 8
        boards[id, default: Board()].forests += 1
        addOxygen(by: id)
    }

    mutating func spendHeat(by id: UUID) {
        guard board(id).stock[Resource.heat.rawValue] >= 8, temperature < 8 else { return }
        boards[id, default: Board()].stock[Resource.heat.rawValue] -= 8
        heatUp(by: id)
    }

    /// Fin de génération : l'énergie devient chaleur, puis chacun reçoit sa production.
    mutating func produce(for players: [UUID]) {
        for id in players {
            var board = board(id)
            board.stock[Resource.heat.rawValue] += board.stock[Resource.energy.rawValue]
            board.stock[Resource.energy.rawValue] = 0
            for resource in Resource.allCases { board.stock[resource.rawValue] += board.production[resource.rawValue] }
            board.stock[Resource.credits.rawValue] = max(0, board.stock[Resource.credits.rawValue] + board.rating)
            boards[id] = board
        }
        generation += 1
    }
}

struct MarsView: View {
    static let key = "fingerpick.mars.v1"
    let players: [Player]
    let skin: GameSkin
    @AppStorage(MarsView.key) private var saved = Data()
    @State private var game = MarsGame()
    @State private var past: [MarsGame] = []
    @State private var selected: UUID?

    private var player: Player? { players.first { $0.id == selected } ?? players.first }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                planet
                playerPicker
                if let player { board(player) }
                HStack(spacing: 10) {
                    Button { if let last = past.popLast() { game = last } } label: {
                        Image(systemName: "arrow.uturn.backward").font(.title3.weight(.bold)).frame(width: 58, height: 58)
                            .background(skin.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .foregroundStyle(Theme.cream)
                    .disabled(past.isEmpty)
                    .opacity(past.isEmpty ? 0.4 : 1)
                    .accessibilityLabel("Annuler la dernière action")
                    Button("Fin de génération \(game.generation)") { change { $0.produce(for: players.map(\.id)) } }
                        .buttonStyle(TokenButton(fill: skin.accent))
                }
                Text(game.isFinished ? "La planète est prête : c'est la dernière génération. Passe au décompte ensuite."
                     : "Toutes les productions sont ajoutées d'un coup, avec le niveau de terraformation en M€.")
                    .font(.footnote).foregroundStyle(Theme.cream.opacity(0.85)).multilineTextAlignment(.center)
            }
            .padding(16)
        }
        .onAppear {
            if let restored = try? JSONDecoder().decode(MarsGame.self, from: saved) { game = restored }
            if selected == nil { selected = players.first?.id }
        }
        .onChange(of: game) { if let data = try? JSONEncoder().encode(game) { saved = data } }
        .sensoryFeedback(.impact, trigger: game)
    }

    private func change(_ action: (inout MarsGame) -> Void) {
        var next = game
        action(&next)
        guard next != game else { return }
        past = Array((past + [game]).suffix(30))
        game = next
    }

    private var planet: some View {
        HStack(spacing: 10) {
            gauge("Température", "\(game.temperature) °C", Double(game.temperature + 30) / 38, "thermometer.high", "#FF7A4D") { $0.heatUp(by: $1) }
            gauge("Oxygène", "\(game.oxygen) %", Double(game.oxygen) / 14, "wind", "#C8E6C0") { $0.addOxygen(by: $1) }
            gauge("Océans", "\(game.oceans) / 9", Double(game.oceans) / 9, "drop.fill", "#6EC1F2") { $0.placeOcean(by: $1) }
        }
    }

    private func gauge(_ name: String, _ value: String, _ progress: Double, _ symbol: String, _ hex: String,
                       _ action: @escaping (inout MarsGame, UUID) -> Void) -> some View {
        Button { if let id = player?.id { change { action(&$0, id) } } } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle().stroke(Theme.cream.opacity(0.15), lineWidth: 9)
                    Circle().trim(from: 0, to: progress).stroke(Color(hex: hex), style: StrokeStyle(lineWidth: 9, lineCap: .round)).rotationEffect(.degrees(-90))
                    Image(systemName: symbol).font(.title2).foregroundStyle(Color(hex: hex))
                }
                .frame(width: 74, height: 74)
                Text(value).font(skin.title(16))
                Text(progress >= 1 ? "Terminé" : name).font(.caption)
            }
            .foregroundStyle(Theme.cream)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(skin.panel, in: RoundedRectangle(cornerRadius: 16))
        }
        .disabled(progress >= 1)
        .accessibilityLabel("\(name), \(value)")
        .accessibilityHint("Monte d'un cran au nom de \(player?.name ?? "ce joueur")")
    }

    private var playerPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(players) { item in
                    Button { selected = item.id } label: {
                        HStack(spacing: 6) {
                            PawnIcon(color: item.color, size: 22)
                            Text(item.name).font(skin.title(15))
                            Text("\(game.board(item.id).rating)").font(skin.title(15)).monospacedDigit()
                        }
                        .foregroundStyle(item.id == player?.id ? Theme.ink : Theme.cream)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 46)
                        .background(item.id == player?.id ? skin.accent : skin.panel, in: Capsule())
                    }
                }
            }
        }
    }

    private func board(_ player: Player) -> some View {
        let board = game.board(player.id)
        return VStack(spacing: 10) {
            HStack {
                Text("Niveau de terraformation").font(.system(.subheadline, design: .rounded).weight(.semibold))
                Spacer()
                stepper(board.rating) { delta in change { $0.boards[player.id, default: .init()].rating = max(0, board.rating + delta) } }
            }
            .padding(.horizontal, 4)
            HStack {
                Text("").frame(maxWidth: .infinity)
                Text("Réserve").frame(width: 128)
                Text("Production").frame(width: 128)
            }
            .font(.caption)
            ForEach(MarsGame.Resource.allCases, id: \.self) { resource in
                let index = resource.rawValue
                HStack {
                    VStack(spacing: 2) {
                        Image(systemName: resource.symbol).font(.title3).foregroundStyle(Color(hex: resource.hex))
                        Text(resource.name).font(.caption).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    stepper(board.stock[index], label: resource.name) { delta in
                        change { $0.boards[player.id, default: .init()].stock[index] = max(0, board.stock[index] + delta) }
                    }
                    stepper(board.production[index], label: "production \(resource.name)") { delta in
                        change { $0.boards[player.id, default: .init()].production[index] = max(resource.minimumProduction, board.production[index] + delta) }
                    }
                }
            }
            HStack(spacing: 8) {
                exchange("Forêt", "8 plantes", board.stock[3] >= 8) { $0.plantForest(by: player.id) }
                exchange("Chauffer", "8 chaleurs", board.stock[5] >= 8 && game.temperature < 8) { $0.spendHeat(by: player.id) }
            }
        }
        .foregroundStyle(Theme.cream)
        .padding(14)
        .background(skin.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func exchange(_ title: String, _ cost: String, _ possible: Bool, action: @escaping (inout MarsGame) -> Void) -> some View {
        Button { change(action) } label: {
            VStack(spacing: 2) { Text(title).font(skin.title(16)); Text(cost).font(.caption) }
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(Theme.cream, in: RoundedRectangle(cornerRadius: 12))
                .opacity(possible ? 1 : 0.35)
        }
        .disabled(!possible)
    }

    /// Un toucher change de 1, un appui long de 5.
    private func stepper(_ value: Int, label: String = "Niveau", change: @escaping (Int) -> Void) -> some View {
        HStack(spacing: 0) {
            ForEach([-1, 1], id: \.self) { sign in
                if sign == 1 { Text("\(value)").font(skin.title(17)).monospacedDigit().frame(width: 40).minimumScaleFactor(0.6) }
                Image(systemName: sign == 1 ? "plus" : "minus")
                    .font(.subheadline.weight(.black))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                    .onTapGesture { change(sign) }
                    .onLongPressGesture { change(sign * 5) }
                    .accessibilityElement()
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel("\(sign == 1 ? "Augmenter" : "Baisser") \(label), \(value)")
            }
        }
        .background(Color.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 12))
    }
}
