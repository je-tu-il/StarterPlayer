import SwiftUI

/// L'ambiance d'un jeu : la même feuille de score ne ressemble pas à celle du voisin.
struct GameSkin {
    let table: Color
    let panel: Color
    let accent: Color
    let symbols: [String]
    let design: Font.Design

    init(_ table: String, _ panel: String, _ accent: String, _ symbols: [String], _ design: Font.Design = .rounded) {
        self.table = Color(hex: table)
        self.panel = Color(hex: panel)
        self.accent = Color(hex: accent)
        self.symbols = symbols
        self.design = design
    }

    func title(_ size: CGFloat) -> Font { .system(size: size, weight: .black, design: design) }

    static let pirate = GameSkin("#1A1418", "#3B2619", "#E9B44C", ["skull", "sailboat.fill", "flag.fill"], .serif)

    static let dice = GameSkin("#5B1D22", "#7A2A30", "#FFD98A", ["die.face.5.fill", "die.face.1.fill"])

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
    ]

    /// Les jeux du même genre se partagent une ambiance ; les plus connus ont la leur.
    static func of(_ game: ScoreGame) -> GameSkin {
        if let skin = byGame[game.id] { return skin }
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
