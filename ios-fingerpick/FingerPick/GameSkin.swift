import SwiftUI

/// L'ambiance d'un jeu : la même feuille de score ne ressemble pas à celle du voisin.
struct GameSkin {
    let table: Color
    let panel: Color
    let accent: Color
    let symbols: [String]
    let design: Font.Design
    var motif: Motif

    init(_ table: String, _ panel: String, _ accent: String, _ symbols: [String], _ design: Font.Design = .rounded, motif: Motif = .diamonds) {
        self.motif = motif
        self.table = Color(hex: table)
        self.panel = Color(hex: panel)
        self.accent = Color(hex: accent)
        self.symbols = symbols
        self.design = design
    }

    func title(_ size: CGFloat) -> Font { .system(size: size, weight: .black, design: design) }

    static let pirate = GameSkin("#1A1418", "#3B2619", "#E9B44C", ["skull", "sailboat.fill", "flag.fill"], .serif, motif: .waves)

    static let dice = GameSkin("#5B1D22", "#7A2A30", "#FFD98A", ["die.face.5.fill", "die.face.1.fill"], motif: .dots)

    private static let byGame: [String: GameSkin] = [
        "skull-king": pirate,
        "terraforming": GameSkin("#3A1410", "#5A231A", "#FF9B5E", ["globe.americas.fill", "drop.fill", "leaf.fill"], .monospaced),
        "ark-nova": GameSkin("#16382F", "#225145", "#F2B84B", ["pawprint.fill", "tree.fill", "bird.fill"]),
        "wingspan": GameSkin("#24445A", "#305A76", "#F6D8A8", ["bird.fill", "leaf.fill"], .serif),
        "wyrmspan": GameSkin("#2D1F3D", "#443058", "#7FE0B8", ["flame.fill", "mountain.2.fill"], .serif),
        "flamecraft": GameSkin("#4A2431", "#653443", "#FFC069", ["flame.fill", "cup.and.saucer.fill"], .serif),
        "7w": GameSkin("#3B2A14", "#573F20", "#F0C35A", ["building.columns.fill", "crown.fill"], .serif),
        "7w-duel": GameSkin("#2F2016", "#4B3423", "#E8A94A", ["building.columns.fill", "shield.fill"], .serif),
        "azul": GameSkin("#12305E", "#1C4684", "#F4C95D", ["square.fill", "diamond.fill"], .serif),
        "azul-summer": GameSkin("#5A2340", "#7A3257", "#FFC95C", ["sun.max.fill", "diamond.fill"], .serif),
        "azul-stained": GameSkin("#1F2A55", "#2F3E78", "#8CE0E8", ["hexagon.fill", "diamond.fill"], .serif),
        "carcassonne": GameSkin("#2A4320", "#3B5C2E", "#F3D27A", ["building.fill", "leaf.fill"], .serif),
        "catan": GameSkin("#6B2C12", "#8A3D1C", "#FFCB57", ["hexagon.fill", "hammer.fill"], .serif),
        "ticket-ride": GameSkin("#2C2A3E", "#423F5C", "#F0A44B", ["tram.fill", "ticket.fill"], .serif),
        "cascadia": GameSkin("#153B3A", "#215453", "#F4B565", ["pawprint.fill", "tree.fill", "fish.fill"]),
        "calico": GameSkin("#4B2A45", "#673C60", "#F8C7A1", ["cat.fill", "circle.grid.2x2.fill"]),
        "harmonies": GameSkin("#1F4238", "#2F5C4F", "#F7C6C7", ["mountain.2.fill", "tree.fill", "drop.fill"]),
        "akropolis": GameSkin("#20486B", "#2E628E", "#FFE3B0", ["building.columns.fill", "hexagon.fill"], .serif),
        "kingdomino": GameSkin("#34305F", "#4A4580", "#FFD45E", ["crown.fill", "leaf.fill"], .serif),
        "agricola": GameSkin("#42371A", "#5E4F28", "#E9D27C", ["leaf.fill", "carrot.fill"], .serif),
        "caverna": GameSkin("#33302E", "#4C4743", "#F0A85A", ["mountain.2.fill", "hammer.fill"], .serif),
        "viticulture": GameSkin("#431A2B", "#60283F", "#E9C98B", ["wineglass.fill", "leaf.fill"], .serif),
        "distilled": GameSkin("#38220F", "#54351B", "#EDB45B", ["flask.fill", "drop.fill"], .serif),
        "everdell": GameSkin("#29401F", "#3C5A2F", "#F2B26B", ["tree.fill", "pawprint.fill", "leaf.fill"], .serif),
        "parks": GameSkin("#1E3F4B", "#2D5968", "#F6B26A", ["mountain.2.fill", "tent.fill", "tree.fill"]),
        "photosynthesis": GameSkin("#1C4028", "#2A5A3A", "#FFD75A", ["sun.max.fill", "tree.fill"]),
        "takenoko": GameSkin("#1D4530", "#2B6045", "#FFB7A0", ["leaf.fill", "pawprint.fill"], .serif),
        "dune-imperium": GameSkin("#4A2A10", "#683E1B", "#FFC062", ["wind", "sun.max.fill"], .monospaced),
        "clank": GameSkin("#2B1E33", "#42304D", "#F2C14B", ["flame.fill", "key.fill"], .serif),
        "small-world": GameSkin("#2B4524", "#3E6035", "#F5B94F", ["shield.fill", "crown.fill"], .serif),
        "splendor": GameSkin("#1E2340", "#30375E", "#F0D48A", ["diamond.fill", "crown.fill"], .serif),
        "splendor-duel": GameSkin("#331D3C", "#4B2E58", "#F0D48A", ["diamond.fill", "crown.fill"], .serif),
        "stone-age": GameSkin("#3D2E1E", "#59452F", "#F0B469", ["flame.fill", "mountain.2.fill"], .serif),
        "quacks": GameSkin("#27391B", "#3A5329", "#C9E265", ["flask.fill", "sparkles"], .serif),
        "camel-up": GameSkin("#6A3F12", "#87541E", "#FFE09A", ["pyramid.fill", "sun.max.fill"], .serif),
        "stone-spirit": GameSkin("#143C49", "#205565", "#9FE8B8", ["leaf.fill", "bolt.fill", "drop.fill"], .serif),
        "pandemic": GameSkin("#14264A", "#203966", "#F2D34E", ["cross.vial.fill", "globe.europe.africa.fill"], .monospaced),
        "king-tokyo": GameSkin("#1F3B1C", "#30562C", "#FF8A3D", ["bolt.fill", "building.2.fill"]),
        "zombie-dice": GameSkin("#22331A", "#364F2B", "#A8E05F", ["brain.fill", "die.face.3.fill"], .monospaced),
        "bang-dice": GameSkin("#4E2A14", "#6D3E21", "#F3C778", ["star.fill", "die.face.6.fill"], .serif),
        "uno": GameSkin("#7C1717", "#9A2424", "#FFD93B", ["rectangle.portrait.fill", "arrow.triangle.2.circlepath"]),
        "skyjo": GameSkin("#114B66", "#1B6688", "#8FF0C5", ["rectangle.portrait.fill", "cloud.fill"]),
        "skyjo-action": GameSkin("#4A2168", "#643089", "#FFD04F", ["rectangle.portrait.fill", "star.fill"]),
        "flip7": GameSkin("#0F4F55", "#1A6B72", "#FFC94A", ["7.circle.fill", "rectangle.portrait.fill"]),
        "take6": GameSkin("#4C1B5E", "#66297D", "#FFC53D", ["6.circle.fill", "exclamationmark.triangle.fill"]),
        "phase10": GameSkin("#1C2C63", "#2A3F85", "#FF9E7A", ["10.circle.fill", "rectangle.portrait.fill"]),
        "wizard": GameSkin("#231B4D", "#352A6E", "#C9B6FF", ["wand.and.stars", "moon.stars.fill"], .serif),
        "the-crew": GameSkin("#0E1B3C", "#1A2C5B", "#7FD6FF", ["moon.stars.fill", "sparkle"], .monospaced),
        "the-mind": GameSkin("#161B2E", "#262D48", "#F5F0FF", ["eye.fill", "circle.fill"]),
        "hanabi": GameSkin("#131638", "#222656", "#FF8FB8", ["sparkles", "sparkle"], .serif),
        "sushi-go": GameSkin("#7B2B3A", "#97394B", "#FFE0B8", ["fish.fill", "fork.knife"]),
        "sushi-go-party": GameSkin("#7B2B3A", "#97394B", "#FFE0B8", ["fish.fill", "fork.knife"]),
        "sea-salt": GameSkin("#124A5C", "#1C647B", "#FFE1B5", ["fish.fill", "water.waves"], .serif),
        "llama": GameSkin("#2A5A3B", "#3B764F", "#FFD982", ["hare.fill", "rectangle.portrait.fill"]),
        "lost-cities": GameSkin("#463114", "#634720", "#8FE0D0", ["map.fill", "mountain.2.fill"], .serif),
        "star-realms": GameSkin("#0D1836", "#192852", "#6FE3FF", ["star.fill", "sparkle"], .monospaced),
        "radlands": GameSkin("#4F1F3B", "#6D2F53", "#FFD23F", ["bolt.fill", "drop.fill"], .monospaced),
        "fox-forest": GameSkin("#1C3B34", "#2B544B", "#FF9A56", ["moon.fill", "tree.fill"], .serif),
        "regicide": GameSkin("#2A1414", "#452222", "#EFC66B", ["crown.fill", "suit.spade.fill"], .serif),
        "mille-bornes": GameSkin("#1D4A33", "#2B6447", "#FFE05C", ["car.fill", "road.lanes"]),
        "yams": dice,
        "yahtzee": dice,
        "qwixx": GameSkin("#26303B", "#3A4756", "#FFE14D", ["die.face.4.fill", "xmark"]),
        "clever": GameSkin("#22313F", "#34485B", "#FFD64A", ["pencil", "die.face.2.fill"]),
        "railroad-ink": GameSkin("#17355E", "#234B82", "#BFE3FF", ["tram.fill", "car.fill"], .monospaced),
        "welcome": GameSkin("#1F5A5E", "#2D777C", "#FFD2A6", ["house.fill", "tree.fill"]),
        "cartographers": GameSkin("#3E3317", "#5A4B25", "#E8D9A8", ["map.fill", "mountain.2.fill"], .serif),
        "chess": GameSkin("#262321", "#3E3935", "#F0E2C4", ["crown.fill", "checkerboard.rectangle"], .serif),
        "go": GameSkin("#5C421B", "#79592A", "#F7E9C8", ["circle.fill", "circle"], .serif),
        "scrabble": GameSkin("#1C4A3B", "#2A6451", "#F3DDA9", ["a.square.fill", "e.square.fill", "w.square.fill"], .serif),
        "dixit": GameSkin("#33285A", "#4A3C7D", "#FFC4DA", ["moon.stars.fill", "hare.fill", "cloud.fill"], .serif),
        "codenames": GameSkin("#2A2F38", "#404856", "#FF8B72", ["eye.fill", "person.fill.questionmark"], .monospaced),
        "model-high": GameSkin("#17443A", "#235C4F", "#FFD15C", ["arrow.up.circle.fill", "trophy.fill"]),
        "model-low": GameSkin("#1D3557", "#2B4B78", "#8FE3FF", ["arrow.down.circle.fill", "trophy.fill"]),
        "model-wins": GameSkin("#4A1D3A", "#672B52", "#FFC46B", ["checkmark.seal.fill", "trophy.fill"]),
        "model-ranks": GameSkin("#3A2A12", "#553F1D", "#FFD36B", ["medal.fill", "list.number"]),
        "model-team": GameSkin("#143F4F", "#1F5A6F", "#9BF0C4", ["person.3.fill", "flag.fill"]),
        "belote": GameSkin("#0F4B3A", "#0A382B", "#FFC83D", ["suit.heart.fill", "suit.club.fill", "crown.fill"], .serif),
        "coinche": GameSkin("#5A1622", "#762233", "#FFD98A", ["suit.spade.fill", "hand.raised.fill", "crown.fill"], .serif),
        "tarot": GameSkin("#241A45", "#372A63", "#F0C96A", ["sun.max.fill", "moon.stars.fill", "crown.fill"], .serif),
        "rami": GameSkin("#134A5A", "#1D6477", "#FFB38A", ["suit.diamond.fill", "rectangle.on.rectangle.fill"], .serif),
        "president": GameSkin("#1A2B52", "#27407A", "#F5CF6B", ["crown.fill", "person.crop.circle.fill"], .serif),
        "cabo": GameSkin("#123B4F", "#1C546E", "#C9A6FF", ["eye.fill", "sparkles"]),
        "trio": GameSkin("#5B2A0E", "#7A3C18", "#FFD54A", ["3.circle.fill", "circle.grid.3x3.fill"]),
        "five-crowns": GameSkin("#43194F", "#5D276C", "#FFD35E", ["crown.fill", "star.fill"], .serif),
        "canasta": GameSkin("#0E4D4A", "#176966", "#FF9F7A", ["7.circle.fill", "rectangle.stack.fill"], .serif),
        "cribbage": GameSkin("#4A2E16", "#674424", "#F2D9A0", ["circle.grid.3x3.fill", "suit.club.fill"], .serif),
        "bridge": GameSkin("#1B3F2B", "#29593E", "#EADFB4", ["suit.spade.fill", "suit.heart.fill", "suit.diamond.fill"], .serif),
        "hearts": GameSkin("#5C1027", "#7C1C38", "#FFB3C1", ["suit.heart.fill", "suit.spade.fill"], .serif),
        "spades": GameSkin("#1A2230", "#2A3548", "#A9C7F0", ["suit.spade.fill", "bag.fill"], .serif),
        "euchre": GameSkin("#1D4027", "#2C5A39", "#F0B95A", ["suit.club.fill", "star.fill"], .serif),
        "gin": GameSkin("#0F4A52", "#19656F", "#BFF0C9", ["wineglass.fill", "suit.diamond.fill"], .serif),
        "pinochle": GameSkin("#3B1F4B", "#543068", "#F3C1E0", ["suit.diamond.fill", "suit.spade.fill"], .serif),
        "skat": GameSkin("#2E2A20", "#474132", "#E4C46A", ["suit.club.fill", "person.fill"], .serif),
        "scopa": GameSkin("#0D4C6B", "#176A92", "#FFD45C", ["sun.max.fill", "wineglass.fill", "circle.circle.fill"], .serif),
        "briscola": GameSkin("#7A2E12", "#99411E", "#FFE08A", ["sun.max.fill", "shield.fill"], .serif),
        "schnapsen": GameSkin("#234A1E", "#33662C", "#FFD98F", ["leaf.fill", "bell.fill"], .serif),
        "500": GameSkin("#17305A", "#24457D", "#FFB057", ["star.fill", "suit.heart.fill"], .serif),
        "oh-hell": GameSkin("#4C1A12", "#6A291E", "#FFB05C", ["arrow.up.arrow.down", "flame.fill"]),
        "whist": GameSkin("#2B3A2A", "#40543E", "#E6D2A2", ["suit.club.fill", "cup.and.saucer.fill"], .serif),
        "pitch": GameSkin("#3A2B12", "#54411F", "#FFCB6B", ["arrow.up.forward", "suit.spade.fill"], .serif),
        "sueca": GameSkin("#0F4F2F", "#1A6B42", "#FF8A70", ["suit.heart.fill", "7.circle.fill"], .serif),
        "mus": GameSkin("#5A1A1A", "#782828", "#F2E3B3", ["circle.circle.fill", "wineglass.fill"], .serif),
        "tute": GameSkin("#5E3A0C", "#7D5018", "#FFE59A", ["crown.fill", "sun.max.fill"], .serif),
        "point-salad": GameSkin("#2F5A1B", "#437A2A", "#FF9D6B", ["carrot.fill", "leaf.fill"]),
        "scout": GameSkin("#6B1F3A", "#8A2F50", "#FFE071", ["tent.fill", "star.fill"]),
        "no-thanks": GameSkin("#5A1E10", "#7A2F1D", "#FFD9C2", ["hand.raised.fill", "circle.fill"]),
        "battle-line": GameSkin("#4A1A14", "#662820", "#F0C67A", ["flag.fill", "shield.fill"], .serif),
        "hero-realms": GameSkin("#2F1B12", "#4A2D20", "#F2A84B", ["shield.fill", "flame.fill"], .serif),
        "the-game": GameSkin("#26100F", "#421D1B", "#FF6F61", ["arrow.up.arrow.down", "exclamationmark.triangle.fill"], .monospaced),
        "claim": GameSkin("#26401C", "#3A5B2C", "#E7D06E", ["crown.fill", "person.3.fill"], .serif),
        "farkle": GameSkin("#5A3410", "#784819", "#FFE08C", ["die.face.1.fill", "die.face.5.fill"], .serif),
        "421": GameSkin("#1F2A44", "#304064", "#FF9F5A", ["die.face.4.fill", "die.face.2.fill", "die.face.1.fill"]),
        "encore": GameSkin("#13405C", "#1E5A80", "#FFDF5C", ["star.fill", "xmark"]),
        "double-clever": GameSkin("#3A2350", "#53346F", "#7DEBC9", ["pencil", "die.face.4.fill"]),
        "triples-clever": GameSkin("#17454A", "#246168", "#FF9ECF", ["pencil", "die.face.6.fill"]),
        "cant-stop": GameSkin("#7A1C12", "#99301F", "#FFE36B", ["octagon.fill", "mountain.2.fill"]),
        "roll-through-ages": GameSkin("#4B3216", "#694925", "#E9C98A", ["pyramid.fill", "building.columns.fill"], .serif),
        "bohnanza-dice": GameSkin("#3E4A17", "#576725", "#FFD27A", ["leaf.fill", "die.face.3.fill"]),
        "qwingo": GameSkin("#4A2466", "#653587", "#FFB84D", ["pentagon.fill", "die.face.5.fill"]),
        "patchwork": GameSkin("#5B2B45", "#7A3D5F", "#A9E4F0", ["scissors", "circle.grid.2x2.fill"], .serif),
        "othello": GameSkin("#11502F", "#1B6C42", "#FFFFFF", ["circle.lefthalf.filled", "circle.fill"]),
        "boggle": GameSkin("#154A7A", "#20639F", "#FFE066", ["character.cursor.ibeam", "hourglass"]),
        "domino": GameSkin("#22262B", "#383E46", "#F4F0E2", ["rectangle.split.2x1.fill", "circle.grid.2x2.fill"]),
        "rummikub": GameSkin("#1B4467", "#285E8C", "#FFB35C", ["number.square.fill", "face.smiling.inverse"]),
        "sequence": GameSkin("#1C4C60", "#286880", "#FF8E72", ["circle.grid.cross.fill", "suit.heart.fill"]),
        "quoridor": GameSkin("#4F2F14", "#6C4420", "#FFD08A", ["rectangle.split.3x3.fill", "arrow.up"], .serif),
        "quarto": GameSkin("#3B2516", "#553824", "#EBCB9A", ["square.fill", "circle.fill", "cylinder.fill"], .serif),
        "backgammon": GameSkin("#3F1D12", "#5B2E1F", "#F1C98B", ["triangle.fill", "circle.fill"], .serif),
        "crokinole": GameSkin("#5A3A17", "#775024", "#FFE3AE", ["target", "circle.fill"], .serif),
        "just-one": GameSkin("#7A5A08", "#977215", "#FFF0B0", ["1.circle.fill", "pencil"]),
    ]

    /// Le motif du tapis, dessiné ton sur ton : on reconnaît le jeu avant d'avoir lu son nom.
    nonisolated enum Motif { case waves, hexagons, rays, tiles, stars, stripes, dots, diamonds, hills }

    private static let motifs: [Motif: Set<String>] = [
        .waves: ["skull-king", "sea-salt", "sushi-go", "sushi-go-party", "harmonies", "parks", "stone-spirit", "scopa", "gin", "distilled", "viticulture", "quacks"],
        .hexagons: ["catan", "terraforming", "akropolis", "cascadia", "ark-nova", "takenoko", "wyrmspan", "small-world", "calico", "quoridor"],
        .rays: ["azul-summer", "camel-up", "photosynthesis", "scout", "uno", "briscola", "king-tokyo", "bang-dice", "flip7", "take6", "tute", "just-one", "model-high", "dune-imperium", "radlands", "crokinole"],
        .tiles: ["azul", "azul-stained", "chess", "scrabble", "rummikub", "qwixx", "clever", "double-clever", "triples-clever", "encore", "boggle", "quarto", "othello", "go", "patchwork", "kingdomino", "sequence", "cartographers", "codenames"],
        .stars: ["star-realms", "the-crew", "wizard", "hanabi", "the-mind", "dixit", "tarot", "cabo", "skyjo-action", "model-wins"],
        .stripes: ["ticket-ride", "mille-bornes", "railroad-ink", "welcome", "backgammon", "phase10", "oh-hell", "the-game", "cant-stop", "bohnanza-dice", "agricola", "pandemic", "model-ranks", "model-low"],
        .dots: ["yams", "yahtzee", "farkle", "421", "zombie-dice", "domino", "cribbage", "qwingo", "trio", "no-thanks", "mus", "skyjo", "llama", "model-team", "flamecraft"],
        .hills: ["everdell", "carcassonne", "wingspan", "caverna", "stone-age", "lost-cities", "clank", "fox-forest", "battle-line", "hero-realms", "claim", "roll-through-ages", "7w", "7w-duel", "point-salad"],
    ]
    private static let motifByGame: [String: Motif] = motifs.reduce(into: [:]) { all, item in for id in item.value { all[id] = item.key } }

    /// Les jeux de cartes classiques gardent le losange du dos des cartes.
    static func motif(of id: String) -> Motif { motifByGame[id] ?? .diamonds }

    static func hasOwn(_ id: String) -> Bool { byGame[id] != nil }

    /// Chaque jeu a son ambiance ; un jeu ajouté plus tard prend celle de sa catégorie en attendant.
    static func of(_ game: ScoreGame) -> GameSkin {
        if var skin = byGame[game.id] { skin.motif = motif(of: game.id); return skin }
        switch game.category {
        case .cards: return GameSkin("#0F4B3A", "#0A382B", "#FFC83D", ["suit.spade.fill", "suit.heart.fill", "suit.club.fill", "suit.diamond.fill"], .serif)
        case .dice: return GameSkin("#4C1F2B", "#69303D", "#FFD27A", ["die.face.5.fill", "die.face.3.fill"])
        case .board: return GameSkin("#1F3552", "#2D4B72", "#FFD27A", ["square.grid.2x2.fill", "flag.fill"])
        }
    }
}

/// Le décor : quelques grands symboles ton sur ton, posés toujours au même endroit.
struct SkinBackground: View {
    let skin: GameSkin

    var body: some View {
        GeometryReader { area in
            ZStack {
                skin.table
                MotifShape(motif: skin.motif).stroke(skin.accent.opacity(0.10), lineWidth: 1.5)
                ForEach(0..<12, id: \.self) { index in
                    let column = CGFloat(index % 3), row = CGFloat(index / 3)
                    SkinSymbol(name: skin.symbols[index % skin.symbols.count], size: 78)
                        .foregroundStyle(skin.accent.opacity(0.07))
                        .rotationEffect(.degrees(Double((index * 47) % 50) - 25))
                        .position(x: area.size.width * (column + 0.5) / 3 + (index / 3 % 2 == 0 ? -22 : 22),
                                  y: area.size.height * (row + 0.5) / 4)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

nonisolated struct MotifShape: Shape {
    let motif: GameSkin.Motif

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let step: CGFloat = 44
        func grid(_ width: CGFloat, _ height: CGFloat, _ draw: (CGPoint, Int, Int) -> Void) {
            for row in 0...Int(rect.height / height) + 1 {
                for column in 0...Int(rect.width / width) + 1 {
                    draw(CGPoint(x: rect.minX + CGFloat(column) * width, y: rect.minY + CGFloat(row) * height), column, row)
                }
            }
        }
        func polygon(_ center: CGPoint, _ radius: CGFloat, _ sides: Int, inner: CGFloat = 1) {
            for index in 0..<sides {
                let angle = CGFloat(index) * 2 * .pi / CGFloat(sides) - .pi / 2
                let reach = index % 2 == 0 ? radius : radius * inner
                let point = CGPoint(x: center.x + cos(angle) * reach, y: center.y + sin(angle) * reach)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
        }
        switch motif {
        case .waves, .hills:
            let height: CGFloat = motif == .waves ? 34 : 88
            let width: CGFloat = motif == .waves ? 60 : 150
            for row in 1...Int(rect.height / height) + 1 {
                let y = rect.minY + CGFloat(row) * height
                var x = rect.minX - (row % 2 == 0 ? width / 2 : 0)
                path.move(to: CGPoint(x: x, y: y))
                while x < rect.maxX {
                    path.addQuadCurve(to: CGPoint(x: x + width, y: y), control: CGPoint(x: x + width / 2, y: y - height))
                    x += width
                }
            }
        case .hexagons:
            let radius: CGFloat = 34
            grid(radius * sqrt(3), radius * 1.5) { point, _, row in
                polygon(CGPoint(x: point.x + (row % 2 == 0 ? 0 : radius * sqrt(3) / 2), y: point.y), radius, 6)
            }
        case .rays:
            let center = CGPoint(x: rect.midX, y: rect.minY - 40)
            for index in 0...36 {
                let angle = CGFloat(index) * .pi / 36
                path.move(to: center)
                path.addLine(to: CGPoint(x: center.x + cos(angle) * rect.height * 1.6, y: center.y + sin(angle) * rect.height * 1.6))
            }
        case .tiles:
            grid(step, step) { point, _, _ in path.addRoundedRect(in: CGRect(x: point.x + 3, y: point.y + 3, width: step - 6, height: step - 6), cornerSize: CGSize(width: 6, height: 6)) }
        case .stars:
            grid(76, 68) { point, column, row in
                polygon(CGPoint(x: point.x + (row % 2 == 0 ? 0 : 38), y: point.y), (column + row) % 3 == 0 ? 11 : 5, 8, inner: 0.35)
            }
        case .stripes:
            var x = rect.minX - rect.height
            while x < rect.maxX {
                path.move(to: CGPoint(x: x, y: rect.maxY))
                path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
                x += 26
            }
        case .dots:
            grid(38, 34) { point, _, row in path.addEllipse(in: CGRect(x: point.x + (row % 2 == 0 ? 0 : 19), y: point.y, width: 9, height: 9)) }
        case .diamonds:
            grid(step, step) { point, _, _ in polygon(point, step / 2, 4) }
        }
        return path
    }
}

struct SkinSymbol: View {
    let name: String
    let size: CGFloat

    var body: some View {
        if name == "skull" { Skull().fill(style: FillStyle(eoFill: true)).frame(width: size, height: size) }
        else { Image(systemName: name).resizable().scaledToFit().frame(width: size, height: size) }
    }
}

/// Une tête de mort dessinée pour l'ambiance pirate.
nonisolated struct Skull: Shape {
    func path(in rect: CGRect) -> Path {
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
            CGRect(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height, width: w * rect.width, height: h * rect.height)
        }
        var head = Path(ellipseIn: box(0.1, 0.02, 0.8, 0.7))
        head = head.union(Path(roundedRect: box(0.27, 0.55, 0.46, 0.4), cornerRadius: rect.width * 0.08))
        var holes = Path()
        holes.addEllipse(in: box(0.22, 0.32, 0.22, 0.24))
        holes.addEllipse(in: box(0.56, 0.32, 0.22, 0.24))
        holes.move(to: CGPoint(x: rect.midX, y: rect.minY + 0.53 * rect.height))
        holes.addLine(to: CGPoint(x: rect.minX + 0.56 * rect.width, y: rect.minY + 0.66 * rect.height))
        holes.addLine(to: CGPoint(x: rect.minX + 0.44 * rect.width, y: rect.minY + 0.66 * rect.height))
        holes.closeSubpath()
        for x in [0.38, 0.485, 0.59] { holes.addRect(box(x, 0.78, 0.03, 0.17)) }
        return head.subtracting(holes)
    }
}
