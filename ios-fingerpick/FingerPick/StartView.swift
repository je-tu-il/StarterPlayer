import Foundation
import SwiftUI

/// Premier écran : on dit les prénoms, puis la roue ou les doigts choisissent qui commence.
struct StartView: View {
    @Binding var screen: AppScreen
    @Binding var players: [Player]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("fingerpick.draws.v1") private var history = Data()
    @AppStorage(Roster.groupsKey) private var groupsData = Data()
    @AppStorage(Roster.profilesKey) private var profilesData = Data()
    @StateObject private var speech = SpeechRecognizerManager()
    @State private var showsWheel = false
    @State private var angle = 0.0
    @State private var spinning = false
    @State private var fingers: [Finger] = []
    @State private var tooMany = false
    @State private var winner: Winner?
    @State private var drawTask: Task<Void, Never>?
    @State private var countdown = 0
    @State private var editing = false
    @State private var edited: Player?
    @State private var asking = false
    @State private var typing = false
    @State private var typed = ""
    @State private var naming = false
    @State private var groupName = ""
    @State private var message: String?
    @State private var showingSettings = false

    struct Winner: Equatable {
        let name: String?
        let color: Color
        let origin: CGPoint
    }

    var body: some View {
        GeometryReader { area in
            ZStack {
                Theme.felt.ignoresSafeArea()
                FingerCatcher(enabled: winner == nil && !spinning && !editing && edited == nil && !typing && !naming && message == nil && !showingSettings,
                              onFingers: { update($0) }, onTooMany: { stopDraw(); tooMany = true })
                    .frame(width: 0, height: 0)
                    .accessibilityHidden(true)

                if showsWheel { wheelStage(in: area.size) } else { namesStage(in: area.size) }
                if fingers.count >= 2 { fingerStage }
                if tooMany { tooManyStage(in: area.size) }

                if let winner {
                    WinnerView(winner: winner, reduceMotion: reduceMotion, again: reset) { screen = .gameSelection }
                }
            }
        }
        .sheet(isPresented: $editing) { PlayersSheet(players: $players) }
        .sheet(isPresented: $showingSettings) { FingerPickSettingsSheet() }
        .sheet(item: $edited) { player in
            PlayerEditSheet(player: player) { updated in
                if let index = players.firstIndex(where: { $0.id == updated.id }) { players[index] = updated; remember() }
            } onDelete: { players.removeAll { $0.id == player.id } }
        }
        .alert("Ajouter un joueur", isPresented: $typing) {
            TextField("Prénom", text: $typed)
            Button("Ajouter") { add(typed); typed = "" }
            Button("Annuler", role: .cancel) { typed = "" }
        }
        .alert("Nom du groupe", isPresented: $naming) {
            TextField("Les copains du vendredi", text: $groupName)
            Button("Garder") { keepGroup() }
            Button("Annuler", role: .cancel) {}
        } message: { Text("Il sera proposé en haut de cet écran.") }
        .alert("FingerPick", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(message ?? "") }
        .onChange(of: scenePhase) {
            guard scenePhase != .active else { return }
            speech.stopListening()
            if winner == nil { reset() }
        }
        .onDisappear { drawTask?.cancel(); speech.stopListening() }
        .sensoryFeedback(.success, trigger: winner) { _, new in new != nil }
        .sensoryFeedback(.impact, trigger: fingers.count)
        .sensoryFeedback(.impact, trigger: players.count)
        .sensoryFeedback(.error, trigger: tooMany) { _, new in new }
    }

    // MARK: Prénoms

    private var groups: [PlayerGroup] { Roster.decode(groupsData) }
    private var profiles: [Player] { Roster.decode(profilesData) }
    private var absent: [Player] {
        profiles.filter { known in !players.contains { $0.id == known.id || Roster.same($0.name, known.name) } }
    }

    private func namesStage(in size: CGSize) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Text("Qui joue ?").font(Theme.title(34)).foregroundStyle(Theme.cream)
                Spacer()
                Button { showingSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.cream.opacity(0.85))
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Réglages")
                .accessibilityIdentifier("start.settings")
                Button("Jeux") { players = Roster.filled(players); screen = .gameSelection }
                    .font(Theme.title(18))
                    .foregroundStyle(Theme.gold)
                    .frame(minWidth: 56, minHeight: 44)
                    .accessibilityIdentifier("start.games")
            }
            .padding(.horizontal, 20)
            if !groups.isEmpty || players.count >= 2 { groupStrip }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 10)], spacing: 10) {
                        ForEach(players) { player in seat(player) }
                        if players.count < Roster.limit {
                            Button { typing = true } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: "plus").font(.title.weight(.heavy)).frame(height: 46)
                                    Text("Ajouter").font(Theme.title(15))
                                }
                                .foregroundStyle(Theme.cream)
                                .frame(maxWidth: .infinity, minHeight: 96)
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.cream.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [6, 6])))
                            }
                            .accessibilityLabel("Ajouter un joueur au clavier")
                        }
                    }
                    if !absent.isEmpty {
                        Text("Déjà venus").font(Theme.title(16)).foregroundStyle(Theme.cream.opacity(0.75))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(absent.prefix(20)) { known in
                                    Button { add(known.name) } label: {
                                        HStack(spacing: 6) { PawnIcon(color: known.color, size: 20); Text(known.name).font(Theme.title(15)) }
                                            .foregroundStyle(Theme.cream)
                                            .padding(.horizontal, 12)
                                            .frame(minHeight: 44)
                                            .background(Theme.deep, in: Capsule())
                                    }
                                    .contextMenu {
                                        Button("Oublier \(known.name)", systemImage: "trash", role: .destructive) {
                                            profilesData = Roster.encode(profiles.filter { $0.id != known.id })
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            if let error = speech.errorMessage {
                Text(error).font(.system(.subheadline, design: .rounded)).foregroundStyle(Theme.gold).padding(.horizontal, 20)
            }
            VStack(spacing: 10) {
                Button(action: microphone) {
                    HStack(spacing: 12) {
                        Image(systemName: speech.isListening ? "waveform" : "mic.fill")
                            .symbolEffect(.variableColor.iterative, isActive: speech.isListening && !reduceMotion)
                        Text(speech.isListening ? "J'écoute, dites vos prénoms" : "Dire les prénoms").minimumScaleFactor(0.7).lineLimit(1)
                    }
                }
                .buttonStyle(TokenButton(fill: speech.isListening ? Color(hex: "#F0705A") : Theme.cream))
                .disabled(asking)
                Button("Lancer la roue") { spin(in: size) }
                    .buttonStyle(TokenButton())
                    .opacity(players.count < 2 ? 0.45 : 1)
                    .disabled(players.count < 2)
                Text("Ou gardez chacun un doigt posé sur l'écran, jusqu'à cinq.")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(Theme.cream)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 12)
    }

    private func seat(_ player: Player) -> some View {
        Button { edited = player } label: {
            VStack(spacing: 6) {
                Pawn().fill(Theme.ink.opacity(0.85)).frame(width: 44, height: 46)
                Text(player.name).font(Theme.title(16)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 96)
            .background(player.color, in: RoundedRectangle(cornerRadius: 18))
        }
        .overlay(alignment: .topTrailing) {
            Button { withAnimation(reduceMotion ? nil : .snappy) { players.removeAll { $0.id == player.id } } } label: {
                Image(systemName: "xmark").font(.caption.weight(.black)).foregroundStyle(Theme.ink)
                    .frame(width: 40, height: 40, alignment: .center)
            }
            .accessibilityLabel("Retirer \(player.name)")
        }
        .transition(.scale.combined(with: .opacity))
    }

    private var groupStrip: some View {
        let current = Roster.group(for: players, in: groups)
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(groups) { group in
                    Button { withAnimation(reduceMotion ? nil : .snappy) { players = group.players } } label: {
                        HStack(spacing: 8) {
                            HStack(spacing: -8) { ForEach(group.players.prefix(4)) { PawnIcon(color: $0.color, size: 22) } }
                            Text(group.name).font(Theme.title(16)).lineLimit(1)
                        }
                        .foregroundStyle(current?.id == group.id ? Theme.ink : Theme.cream)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 48)
                        .background(current?.id == group.id ? Theme.cream : Theme.deep, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .contextMenu {
                        if players.count >= 2, current == nil {
                            Button("Remplacer par la table actuelle", systemImage: "arrow.triangle.2.circlepath") {
                                groupsData = Roster.encode(groups.map { $0.id == group.id ? PlayerGroup(id: $0.id, name: $0.name, players: players) : $0 })
                            }
                        }
                        Button("Supprimer ce groupe", systemImage: "trash", role: .destructive) {
                            groupsData = Roster.encode(groups.filter { $0.id != group.id })
                        }
                    }
                }
                if current == nil, players.count >= 2, !players.allSatisfy({ $0.name.hasPrefix("Joueur ") }) {
                    Button { groupName = Roster.title(for: players); naming = true } label: {
                        Label("Garder ce groupe", systemImage: "square.and.arrow.down")
                            .font(Theme.title(16)).foregroundStyle(Theme.gold).padding(.horizontal, 14).frame(minHeight: 48)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.gold, lineWidth: 2))
                    }
                }
                Button { editing = true } label: {
                    Image(systemName: "arrow.up.arrow.down").font(.headline).foregroundStyle(Theme.cream).frame(width: 48, height: 48)
                }
                .accessibilityLabel("Changer l'ordre, sauvegarder")
            }
            .padding(.horizontal, 20)
        }
    }

    private func add(_ name: String) {
        withAnimation(reduceMotion ? nil : .snappy) { players = Roster.adding(name, to: players, profiles: profiles) }
        remember()
    }

    private func remember() { profilesData = Roster.encode(Roster.remembering(players, in: profiles)) }

    private func keepGroup() {
        let name = groupName.trimmingCharacters(in: .whitespacesAndNewlines)
        let group = PlayerGroup(name: name.isEmpty ? Roster.title(for: players) : String(name.prefix(40)), players: players)
        groupsData = Roster.encode(Array(([group] + groups).prefix(20)))
    }

    private func microphone() {
        if speech.isListening { speech.stopListening(); return }
        asking = true
        Task { @MainActor in
            defer { asking = false }
            let granted = await speech.requestAuthorization()
            guard scenePhase == .active else { return }
            if granted { speech.startListening(contextualNames: profiles.map(\.name), onNameDetected: add) }
            else { message = "Autorise le microphone et la reconnaissance vocale dans Réglages, ou tape les prénoms." }
        }
    }

    // MARK: Roue

    private func wheelStage(in size: CGSize) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button { reset(); showsWheel = false } label: {
                    Label("Joueurs", systemImage: "chevron.left").font(Theme.title(18)).foregroundStyle(Theme.gold).frame(minHeight: 44)
                }
                Spacer()
            }
            Text("Qui commence ?").font(Theme.title(34)).foregroundStyle(Theme.cream)
            Spacer(minLength: 40)
            ZStack {
                WheelView(players: players, angle: angle)
                Button("Lancer") { spin(in: size) }
                    .font(Theme.title(17))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 88, height: 88)
                    .background(Theme.cream, in: Circle())
                    .accessibilityLabel("Relancer la roue")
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
        }
        .padding(20)
        .disabled(spinning)
    }

    private func spin(in size: CGSize) {
        guard !spinning, winner == nil, players.count >= 2, let index = players.indices.randomElement() else { return }
        speech.stopListening()
        showsWheel = true
        let chosen = players[index]
        spinning = true
        let end = WheelMath.target(from: angle, index: index, count: players.count, jitter: Double.random(in: -0.35...0.35))
        drawTask = Task { @MainActor in
            // La roue doit être affichée avant de tourner.
            do { try await Task.sleep(for: .milliseconds(80)) } catch { return }
            withAnimation(reduceMotion ? nil : .timingCurve(0.12, 0.7, 0.12, 1, duration: 3.6)) { angle = end }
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
            Theme.felt
            GeometryReader { full in
                let origin = full.frame(in: .global).origin
                ForEach(fingers) { finger in
                    Circle()
                        .fill(AppPalette.color(at: finger.id).opacity(0.35))
                        .stroke(AppPalette.color(at: finger.id), lineWidth: 12)
                        .frame(width: 150, height: 150)
                        .phaseAnimator(reduceMotion ? [1] : [1, 1.12]) { view, scale in view.scaleEffect(scale) } animation: { _ in .easeInOut(duration: 0.5) }
                        .position(x: finger.location.x - origin.x, y: finger.location.y - origin.y)
                }
            }
            VStack(spacing: 6) {
                Text(countdown > 0 ? "\(countdown)" : "").font(Theme.title(120))
                Text("Ne bougez plus").font(Theme.title(22))
            }
            .foregroundStyle(Theme.cream)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func tooManyStage(in size: CGSize) -> some View {
        ZStack {
            Color(hex: "#F0705A").ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                Text("Trop de doigts !").font(Theme.title(44)).multilineTextAlignment(.center)
                Text("Un iPhone ne peut suivre que cinq doigts. À six ou plus, passez par la roue.")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .multilineTextAlignment(.center)
                Spacer()
                Button(players.count >= 2 ? "Lancer la roue" : "Ajouter les prénoms") {
                    tooMany = false
                    if players.count >= 2 { spin(in: size) }
                }
                .buttonStyle(TokenButton(fill: Theme.ink, ink: Theme.cream))
                Button("Réessayer à cinq") { tooMany = false }.font(Theme.title(18)).frame(minHeight: 48)
            }
            .foregroundStyle(Theme.ink)
            .padding(24)
        }
    }

    private func update(_ now: [Finger]) {
        guard winner == nil, !spinning else { return }
        let changed = now.map(\.id) != fingers.map(\.id)
        if now.count >= 2 { tooMany = false; speech.stopListening() }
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

    private func stopDraw() {
        drawTask?.cancel()
        countdown = 0
        fingers = []
    }

    private func reset() {
        stopDraw()
        spinning = false
        tooMany = false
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
