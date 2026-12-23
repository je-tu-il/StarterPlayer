import Foundation
import SwiftUI

/// Premier écran : la roue est prête, sans menu ni réglage.
struct StartView: View {
    @Binding var screen: AppScreen
    @Binding var players: [Player]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("fingerpick.draws.v1") private var history = Data()
    @State private var angle = 0.0
    @State private var spinning = false
    @State private var fingers: [Finger] = []
    @State private var winner: Winner?
    @State private var drawTask: Task<Void, Never>?
    @State private var countdown = 0
    @State private var editing = false

    struct Winner: Equatable {
        let name: String?
        let color: Color
        let origin: CGPoint
    }

    var body: some View {
        GeometryReader { area in
            ZStack {
                Theme.felt.ignoresSafeArea()
                TouchSurface(onFingers: { update($0) }, onTap: { spin(in: area.size) })
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                if fingers.count >= 2 { fingerStage } else { wheelStage(in: area.size) }

                if let winner {
                    WinnerView(winner: winner, reduceMotion: reduceMotion, again: reset) { screen = .gameSelection }
                }
            }
            .coordinateSpace(.named("start"))
        }
        .sheet(isPresented: $editing) { PlayersSheet(players: $players) }
        .onChange(of: scenePhase) { if scenePhase != .active, winner == nil { reset() } }
        .onDisappear { drawTask?.cancel() }
        .sensoryFeedback(.success, trigger: winner) { _, new in new != nil }
        .sensoryFeedback(.impact, trigger: fingers.count)
    }

    // MARK: Roue

    private func wheelStage(in size: CGSize) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("Qui commence ?").font(Theme.title(30)).foregroundStyle(Theme.cream).allowsHitTesting(false)
                Spacer()
                Button("Jeux") { screen = .gameSelection }
                    .font(Theme.title(18))
                    .foregroundStyle(Theme.gold)
                    .frame(minWidth: 56, minHeight: 44)
                    .accessibilityIdentifier("start.games")
            }
            Spacer(minLength: 12)
            ZStack {
                WheelView(players: players, angle: angle).allowsHitTesting(false)
                Button("Lancer") { spin(in: size) }
                    .font(Theme.title(17))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 88, height: 88)
                    .background(Theme.cream, in: Circle())
                    .accessibilityLabel("Lancer la roue")
                Pawn()
                    .fill(Theme.gold)
                    .stroke(Theme.ink, lineWidth: 3)
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(180))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .offset(y: -34)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .aspectRatio(1, contentMode: .fit)
            Spacer(minLength: 12)
            Text(players.count > 5 ? "Touche la roue." : "Touche la roue, ou posez chacun un doigt.")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(Theme.cream)
                .multilineTextAlignment(.center)
                .allowsHitTesting(false)
            HStack(spacing: 10) {
                round("minus", "Enlever un joueur", disabled: players.count <= 2) { players.removeLast() }
                Button { editing = true } label: {
                    HStack(spacing: 8) {
                        HStack(spacing: -7) {
                            ForEach(players.prefix(5)) { PawnIcon(color: $0.color, size: 24) }
                        }
                        Text("\(players.count) joueurs").font(Theme.title(18))
                    }
                    .foregroundStyle(Theme.cream)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Theme.deep, in: RoundedRectangle(cornerRadius: 16))
                }
                .accessibilityHint("Changer les prénoms")
                round("plus", "Ajouter un joueur", disabled: players.count >= 24) { players.append(.numbered(in: players)) }
            }
            .padding(.top, 14)
        }
        .padding(20)
        .disabled(spinning)
    }

    private func round(_ symbol: String, _ label: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2.weight(.heavy))
                .foregroundStyle(Theme.cream)
                .frame(width: 56, height: 56)
                .background(Theme.deep, in: RoundedRectangle(cornerRadius: 16))
                .opacity(disabled ? 0.4 : 1)
        }
        .disabled(disabled)
        .accessibilityLabel(label)
    }

    private func spin(in size: CGSize) {
        guard !spinning, winner == nil, players.count >= 2, let index = players.indices.randomElement() else { return }
        let chosen = players[index]
        spinning = true
        let end = WheelMath.target(from: angle, index: index, count: players.count, jitter: Double.random(in: -0.35...0.35))
        withAnimation(reduceMotion ? nil : .timingCurve(0.12, 0.7, 0.12, 1, duration: 3.6)) { angle = end }
        drawTask = Task { @MainActor in
            do { try await Task.sleep(for: .seconds(reduceMotion ? 0.2 : 3.9)) } catch { return }
            spinning = false
            startWith(chosen)
            announce(Winner(name: chosen.name, color: chosen.color, origin: CGPoint(x: size.width / 2, y: size.height / 2)),
                     record: DrawRecord(mode: .wheel, roster: players.map(\.id), winner: chosen.id, lines: ["Commence : \(chosen.name)"]))
        }
    }

    /// Le gagnant passe en premier, le reste garde l'ordre autour de la table.
    private func startWith(_ player: Player) {
        guard let index = players.firstIndex(of: player) else { return }
        players = Array(players[index...] + players[..<index])
        angle = 0
    }

    // MARK: Doigts

    private var fingerStage: some View {
        ZStack {
            ForEach(fingers) { finger in
                Circle()
                    .fill(AppPalette.color(at: finger.id))
                    .stroke(Theme.cream, lineWidth: 6)
                    .frame(width: 116, height: 116)
                    .position(finger.location)
            }
            Text(countdown > 0 ? "\(countdown)" : "")
                .font(Theme.title(120))
                .foregroundStyle(Theme.cream)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func update(_ now: [Finger]) {
        guard winner == nil, !spinning else { return }
        let changed = now.map(\.id) != fingers.map(\.id)
        fingers = now
        guard changed else { return }
        drawTask?.cancel()
        countdown = 0
        guard now.count >= 2 else { return }
        drawTask = Task { @MainActor in
            for second in [3, 2, 1] {
                countdown = second
                do { try await Task.sleep(for: .seconds(0.8)) } catch { return }
            }
            guard !Task.isCancelled, let chosen = fingers.randomElement() else { return }
            countdown = 0
            announce(Winner(name: nil, color: AppPalette.color(at: chosen.id), origin: chosen.location),
                     record: DrawRecord(mode: .touch, roster: [], winner: nil, lines: ["Tirage au doigt"]))
        }
    }

    private func announce(_ result: Winner, record: DrawRecord) {
        history = DrawHistory.appending(record, to: history)
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.45)) { winner = result }
    }

    private func reset() {
        drawTask?.cancel()
        spinning = false
        countdown = 0
        fingers = []
        winner = nil
    }
}

private struct WinnerView: View {
    let winner: StartView.Winner
    let reduceMotion: Bool
    let again: () -> Void
    let next: () -> Void
    @State private var grown = false

    var body: some View {
        ZStack {
            Circle()
                .fill(winner.color)
                .frame(width: 2600, height: 2600)
                .scaleEffect(grown ? 1 : 0.04)
                .position(winner.origin)
                .ignoresSafeArea()
            VStack(spacing: 8) {
                Spacer()
                Pawn()
                    .fill(Theme.cream)
                    .stroke(Theme.ink, lineWidth: 6)
                    .frame(width: 170, height: 170)
                    .accessibilityHidden(true)
                Text(winner.name ?? "C'est toi !")
                    .font(Theme.title(64))
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                Text(winner.name == nil ? "Le doigt de cette couleur commence" : "commence")
                    .font(Theme.title(24))
                    .multilineTextAlignment(.center)
                Spacer()
                Button("Choisir un jeu", action: next)
                    .buttonStyle(TokenButton(fill: Theme.ink, ink: Theme.cream))
                Button("Relancer", action: again)
                    .font(Theme.title(18))
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .foregroundStyle(Theme.ink)
            .padding(24)
            .opacity(grown ? 1 : 0)
        }
        .contentShape(Rectangle())
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.55)) { grown = true } }
    }
}

extension Player {
    static func numbered(in players: [Player]) -> Player {
        let names = Set(players.map(\.name))
        let number = (1...60).first { !names.contains("Joueur \($0)") } ?? players.count + 1
        let used = Set(players.map(\.colorHex))
        let hex = AppPalette.colors.first { !used.contains($0.hex) }?.hex ?? AppPalette.hex(at: players.count)
        return Player(name: "Joueur \(number)", colorHex: hex)
    }
}
