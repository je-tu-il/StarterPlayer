import SwiftUI

/// Une donne de tarot, de belote ou de coinche, racontée comme à table : qui prend, quoi, et combien de points.
struct DealSheet: View {
    let game: ScoreGame
    let skin: GameSkin
    let players: [Player]
    /// Points de belote remis en jeu par la donne précédente.
    let pot: Int
    let onSave: ([Int], Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var taker = 0
    @State private var partner = 1
    @State private var contract = 2
    @State private var bouts = 1
    @State private var points = 50
    @State private var petit = 0
    @State private var handful = 0
    @State private var slam = 0
    @State private var bid = 80
    @State private var coefficient = 1
    @State private var belote = 0
    @State private var ourMelds = 0
    @State private var theirMelds = 0

    static func supports(_ game: ScoreGame, players: Int) -> Bool {
        switch game.id {
        case "tarot": (3...5).contains(players)
        case "belote", "coinche": players == 2 || players == 4
        default: false
        }
    }

    private var isTarot: Bool { game.id == "tarot" }
    private var camps: [String] {
        players.count == 4 ? ["\(players[0].name) et \(players[2].name)", "\(players[1].name) et \(players[3].name)"] : players.map(\.name)
    }

    private var result: (scores: [Int], pot: Int) {
        if isTarot {
            let value = DealMath.tarot(points: points, bouts: bouts, multiplier: contract, petit: petit, handful: handful, slam: slam)
            return (DealMath.tarotShares(value, players: players.count, taker: taker, partner: players.count == 5 ? partner : nil), 0)
        }
        let pair: (Int, Int), left: Int
        if game.id == "belote" {
            let deal = DealMath.belote(points: points, belote: belote, melds: (ourMelds, theirMelds), pot: pot)
            pair = (deal.0, deal.1); left = deal.pot
        } else {
            pair = DealMath.coinche(points: points, contract: bid, coefficient: coefficient, belote: belote); left = 0
        }
        let camp = taker == 0 ? [pair.0, pair.1] : [pair.1, pair.0]
        return (players.count == 4 ? camp + camp : camp, left)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    if isTarot { tarot } else { trumps }
                    Section("Cette donne rapporte") {
                        ForEach(players.indices, id: \.self) { index in
                            LabeledContent {
                                Text(result.scores[index].formatted(.number.sign(strategy: .always(includingZero: false))))
                                    .font(skin.title(22)).monospacedDigit()
                                    .foregroundStyle(result.scores[index] > 0 ? skin.accent : Theme.cream)
                            } label: {
                                HStack { PawnIcon(color: players[index].color, size: 24); Text(players[index].name) }
                            }
                        }
                        if result.pot > 0 { Text("Litige : \(result.pot) points iront au vainqueur de la prochaine donne.").font(.footnote) }
                    }
                }
                .listRowBackground(skin.panel.opacity(0.94))
                .foregroundStyle(Theme.cream)
            }
            .scrollContentBackground(.hidden)
            .background(SkinBackground(skin: skin))
            .fontDesign(skin.design)
            .tint(skin.accent)
            .navigationTitle("Nouvelle donne")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(skin.panel, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") { onSave(result.scores, result.pot); dismiss() }
                }
            }
            .onAppear { if !isTarot { points = 82 } }
        }
    }

    @ViewBuilder private var tarot: some View {
        Section("Le contrat") {
            Picker("Preneur", selection: $taker) { names }
            if players.count == 5 { Picker("Appelé", selection: $partner) { names } }
            Picker("Enchère", selection: $contract) {
                Text("Petite").tag(1); Text("Garde").tag(2); Text("Garde sans").tag(4); Text("Garde contre").tag(6)
            }
        }
        Section {
            Picker("Bouts", selection: $bouts) { ForEach(0..<4) { Text("\($0)").tag($0) } }.pickerStyle(.segmented)
            pointsSlider(0...91)
        } header: {
            Text("Bouts et points du preneur")
        } footer: {
            let gap = points - DealMath.tarotTargets[bouts]
            Text(gap >= 0 ? "Fait de \(gap)." : "Chuté de \(-gap).").foregroundStyle(Theme.cream)
        }
        Section("Primes") {
            Picker("Petit au bout", selection: $petit) { Text("Non").tag(0); Text("Pour le preneur").tag(1); Text("Pour la défense").tag(-1) }
            Picker("Poignée", selection: $handful) { Text("Aucune").tag(0); Text("Simple").tag(20); Text("Double").tag(30); Text("Triple").tag(40) }
            Picker("Chelem", selection: $slam) {
                Text("Non").tag(0); Text("Annoncé et fait").tag(400); Text("Fait sans annonce").tag(200); Text("Annoncé, chuté").tag(-200)
            }
        }
    }

    @ViewBuilder private var trumps: some View {
        Section("Le contrat") {
            Picker("Preneur", selection: $taker) { ForEach(0..<2) { Text(camps[$0]).tag($0) } }
            if game.id == "coinche" {
                Picker("Annonce", selection: $bid) {
                    ForEach(Array(stride(from: 80, through: 180, by: 10)), id: \.self) { Text("\($0)").tag($0) }
                    Text("Capot").tag(250)
                }
                Picker("Contre", selection: $coefficient) { Text("Non").tag(1); Text("Coinché").tag(2); Text("Surcoinché").tag(4) }
                    .pickerStyle(.segmented)
            }
        }
        Section {
            pointsSlider(0...162)
        } header: {
            Text("Points des plis du preneur")
        } footer: {
            Text("Dix de der compris. Défense : \(162 - points). Glisse au bout pour un capot.").foregroundStyle(Theme.cream)
        }
        Section("Annonces") {
            Picker("Belote et rebelote", selection: $belote) { Text("Non").tag(0); Text("Preneur").tag(1); Text("Défense").tag(-1) }
            if game.id == "belote" {
                Stepper("Annonces du preneur : \(ourMelds)", value: $ourMelds, in: 0...500, step: 10)
                Stepper("Annonces de la défense : \(theirMelds)", value: $theirMelds, in: 0...500, step: 10)
            }
        }
    }

    private var names: some View { ForEach(players.indices, id: \.self) { Text(players[$0].name).tag($0) } }

    private func pointsSlider(_ range: ClosedRange<Int>) -> some View {
        VStack(spacing: 4) {
            Stepper(value: $points, in: range) { Text("\(points)").font(skin.title(34)).monospacedDigit() }
            Slider(value: Binding(get: { Double(points) }, set: { points = Int($0.rounded()) }), in: Double(range.lowerBound)...Double(range.upperBound))
                .accessibilityLabel("Points du preneur")
        }
    }
}
