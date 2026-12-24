import Foundation

/// Les jeux dont le barème se calcule : on tape ce qu'on voit sur la table, l'application fait le reste.
enum Formulas {
    /// La liste des cases a changé pour ces jeux : leurs anciennes parties restent sous l'ancienne clé.
    static func storageKey(_ id: String) -> String {
        "fingerpick.catalog.\(fields[id] == nil ? "v1" : "v2").\(id)"
    }

    private static let akropolis: [ScoreField] = {
        var fields: [ScoreField] = []
        for name in ["Habitations", "Marchés", "Casernes", "Temples", "Jardins"] {
            fields.append(ScoreField(name, 0...100, hint: "valeur du quartier"))
            fields.append(ScoreField("Étoiles \(name.lowercased())", 0...30, hint: "multiplient"))
        }
        return fields + [ScoreField("Pierres", 0...50)]
    }()

    private static let expeditions: [ScoreField] = {
        var fields: [ScoreField] = []
        for color in ["Jaune", "Bleu", "Blanc", "Vert", "Rouge", "Violet"] {
            fields.append(ScoreField("\(color) : somme", 0...54, hint: color == "Violet" ? "si vous jouez à six couleurs" : "cartes 2 à 10"))
            fields.append(ScoreField("\(color) : paris", 0...3))
            fields.append(ScoreField("\(color) : cartes posées", 0...12, hint: "paris compris"))
        }
        return fields
    }()

    static let fields: [String: [ScoreField]] = [
        "7w": [
            ScoreField("Conflits", -50...100, hint: "jetons militaires"),
            ScoreField("Pièces", 0...500, hint: "3 pièces = 1 point"),
            ScoreField("Merveille", 0...100), ScoreField("Bâtiments civils", 0...200),
            ScoreField("Commerce", 0...100), ScoreField("Guildes", 0...100),
            ScoreField("Tablettes", 0...20, hint: "nombre"), ScoreField("Compas", 0...20, hint: "nombre"),
            ScoreField("Rouages", 0...20, hint: "nombre"), ScoreField("Science au choix", 0...4, hint: "placée au mieux"),
        ],
        "7w-duel": [
            ScoreField("Civil", 0...200), ScoreField("Science", 0...100), ScoreField("Commerce", 0...100),
            ScoreField("Guildes", 0...100), ScoreField("Merveilles", 0...100), ScoreField("Progrès", 0...100),
            ScoreField("Pièces", 0...500, hint: "3 pièces = 1 point"), ScoreField("Militaire", 0...10, hint: "0, 2, 5 ou 10"),
        ],
        "ticket-ride": [
            ScoreField("Routes de 1", 0...45, weight: 1, hint: "nombre, × 1"), ScoreField("Routes de 2", 0...22, weight: 2, hint: "nombre, × 2"),
            ScoreField("Routes de 3", 0...15, weight: 4, hint: "nombre, × 4"), ScoreField("Routes de 4", 0...11, weight: 7, hint: "nombre, × 7"),
            ScoreField("Routes de 5", 0...9, weight: 10, hint: "nombre, × 10"), ScoreField("Routes de 6", 0...7, weight: 15, hint: "nombre, × 15"),
            ScoreField("Routes de 8", 0...5, weight: 21, hint: "Europe, × 21"),
            ScoreField("Destinations réussies", 0...500), ScoreField("Destinations manquées (négatif)", -500...0),
            ScoreField("Gares restantes", 0...3, weight: 4, hint: "Europe, × 4"), ScoreField("Chemin le plus long", 0...1, weight: 10, hint: "+ 10"),
        ],
        "catan": [
            ScoreField("Colonies", 0...5, hint: "nombre, × 1"), ScoreField("Villes", 0...4, weight: 2, hint: "nombre, × 2"),
            ScoreField("Cartes victoire", 0...20), ScoreField("Route la plus longue", 0...1, weight: 2),
            ScoreField("Armée la plus grande", 0...1, weight: 2), ScoreField("Autres points", 0...20, hint: "extensions"),
        ],
        "azul": [
            ScoreField("Piste de score", 0...300, hint: "fin de la dernière manche"), ScoreField("Lignes complètes", 0...5, weight: 2, hint: "nombre, × 2"),
            ScoreField("Colonnes complètes", 0...5, weight: 7, hint: "nombre, × 7"), ScoreField("Couleurs complètes", 0...5, weight: 10, hint: "nombre, × 10"),
        ],
        "akropolis": akropolis,
        "patchwork": [
            ScoreField("Boutons", 0...200), ScoreField("Tuile 7 × 7", 0...1, weight: 7), ScoreField("Cases vides (négatif)", -81...0, weight: 2, hint: "nombre, × 2"),
        ],
        "agricola": [
            ScoreField("Champs", 0...15, hint: "nombre"), ScoreField("Pâturages", 0...15, hint: "nombre"),
            ScoreField("Céréales", 0...60, hint: "nombre"), ScoreField("Légumes", 0...30, hint: "nombre"),
            ScoreField("Moutons", 0...60, hint: "nombre"), ScoreField("Sangliers", 0...60, hint: "nombre"), ScoreField("Bœufs", 0...60, hint: "nombre"),
            ScoreField("Cases vides (négatif)", -15...0, hint: "nombre"), ScoreField("Étables clôturées", 0...4, hint: "nombre"),
            ScoreField("Pièces en argile", 0...15, hint: "nombre, × 1"), ScoreField("Pièces en pierre", 0...15, weight: 2, hint: "nombre, × 2"),
            ScoreField("Famille", 0...6, weight: 3, hint: "personnes, × 3"), ScoreField("Mendicité (négatif)", -30...0, weight: 3, hint: "cartes, × 3"),
            ScoreField("Points des cartes", -20...100),
        ],
        "sushi-go": [
            ScoreField("Tempuras", 0...14, hint: "5 par paire"), ScoreField("Sashimis", 0...14, hint: "10 par trio"),
            ScoreField("Raviolis", 0...14, hint: "1, 3, 6, 10, 15"), ScoreField("Nigiris", 0...60, hint: "points, wasabi compris"),
            ScoreField("Makis", 0...6, hint: "points : 6 ou 3"), ScoreField("Puddings", -6...6, hint: "à la fin : 6 ou -6"),
        ],
        "lost-cities": expeditions,
        "ark-nova": [
            ScoreField("Attrait", 0...300, hint: "position finale"),
            ScoreField("Repère Conservation (négatif)", -200...0, hint: "plus petit attrait de sa zone"),
        ],
        "stone-spirit": [
            ScoreField("Victoire", 0...1), ScoreField("Difficulté", 0...20), ScoreField("Cartes Envahisseur", 0...15, hint: "gagné : en pioche, perdu : sorties"),
            ScoreField("Dahans en vie", 0...100), ScoreField("Désolation sur l’île", 0...100), ScoreField("Joueurs", 1...6),
        ],
    ]

    /// `nil` : le jeu additionne simplement ses cases.
    static func score(_ id: String, _ v: [Int]) -> Int? {
        switch id {
        case "7w": return v[0] + v[1] / 3 + v[2...5].reduce(0, +) + science(v[6], v[7], v[8], jokers: v[9])
        case "7w-duel": return v[0...5].reduce(0, +) + v[6] / 3 + v[7]
        case "akropolis":
            var total = v[10]
            for district in stride(from: 0, to: 10, by: 2) { total += v[district] * v[district + 1] }
            return total
        case "agricola":
            let farm: Int = step(v[0], [2, 3, 4, 5]) + step(v[1], [1, 2, 3, 4]) + step(v[2], [1, 4, 6, 8]) + step(v[3], [1, 2, 3, 4])
            let animals: Int = step(v[4], [1, 4, 6, 8]) + step(v[5], [1, 3, 5, 7]) + step(v[6], [1, 2, 4, 6])
            let house: Int = v[8] + v[9] + 2 * v[10] + 3 * v[11]
            let rest: Int = v[7] + 3 * v[12] + v[13]
            return farm + animals + house + rest
        case "sushi-go":
            let dumplings = min(v[2], 5)
            let sets: Int = v[0] / 2 * 5 + v[1] / 3 * 10 + dumplings * (dumplings + 1) / 2
            return sets + v[3] + v[4] + v[5]
        case "lost-cities":
            var total = 0
            for start in stride(from: 0, to: v.count, by: 3) where v[start + 2] > 0 {
                total += (v[start] - 20) * (1 + v[start + 1])
                if v[start + 2] >= 8 { total += 20 }
            }
            return total
        case "stone-spirit":
            let result = v[0] == 1 ? 5 * v[1] + 10 + 2 * v[2] : 2 * v[1] + v[2]
            return result + v[3] / max(1, v[5]) - v[4] / max(1, v[5])
        default: return nil
        }
    }

    /// Chaque symbole vaut son carré, chaque trio différent 7 points ; un symbole au choix va là où il rapporte le plus.
    static func science(_ a: Int, _ b: Int, _ c: Int, jokers: Int) -> Int {
        guard jokers > 0 else { return a * a + b * b + c * c + 7 * min(a, b, c) }
        return max(science(a + 1, b, c, jokers: jokers - 1), science(a, b + 1, c, jokers: jokers - 1), science(a, b, c + 1, jokers: jokers - 1))
    }

    /// Barème d'Agricola : -1 sans rien, puis un point par palier franchi.
    private static func step(_ count: Int, _ levels: [Int]) -> Int {
        let reached = levels.filter { count >= $0 }.count
        return reached == 0 ? -1 : reached
    }
}

/// Les donnes de tarot, belote et coinche : le contrat suffit, l'application répartit les points.
nonisolated enum DealMath {
    static let tarotTargets = [56, 51, 41, 36]

    /// Ce que chaque défenseur paie au preneur, signé. Barème de la Fédération française de tarot.
    static func tarot(points: Int, bouts: Int, multiplier: Int, petit: Int, handful: Int, slam: Int) -> Int {
        let gap = points - tarotTargets[min(3, max(0, bouts))]
        let sign = gap >= 0 ? 1 : -1
        return sign * (25 + abs(gap)) * multiplier + petit * 10 * multiplier + sign * handful + slam
    }

    /// Les scores s'annulent toujours. À cinq, le partenaire appelé touche une part et le preneur deux.
    static func tarotShares(_ value: Int, players: Int, taker: Int, partner: Int?) -> [Int] {
        var scores = Array(repeating: -value, count: players)
        if players == 5, let partner, partner != taker {
            scores[partner] = value
            scores[taker] = 2 * value
        } else {
            scores[taker] = (players - 1) * value
        }
        return scores
    }

    /// Scores (preneur, défense). `belote` : 1 pour le preneur, -1 pour la défense, 0 sinon.
    static func belote(points: Int, belote: Int, melds: (Int, Int), pot: Int) -> (Int, Int, pot: Int) {
        let all = 162
        let ours = (points == all ? 252 : points) + melds.0 + (belote == 1 ? 20 : 0)
        let theirs = (points == 0 ? 252 : all - points) + melds.1 + (belote == -1 ? 20 : 0)
        let bonus = (belote == 1 ? 20 : 0, belote == -1 ? 20 : 0)
        // Un capot efface les points de l'adversaire, sauf sa belote.
        if points == all { return (ours + pot, bonus.1, 0) }
        if ours > theirs { return (ours + pot, theirs, 0) }
        if ours == theirs { return (0, theirs, pot + ours) }
        return (bonus.0, (points == 0 ? 252 : all) + melds.0 + melds.1 + bonus.1 + pot, 0)
    }

    /// Règle « points faits + points demandés » ; contrée ou surcontrée, le camp gagnant prend tout.
    static func coinche(points: Int, contract: Int, coefficient: Int, belote: Int) -> (Int, Int) {
        let bonus = (belote == 1 ? 20 : 0, belote == -1 ? 20 : 0)
        let made = contract == 250 ? points == 162 : points + bonus.0 >= contract && points + bonus.0 > 162 - points + bonus.1
        if made {
            if coefficient > 1 { return (160 + contract * coefficient + bonus.0, bonus.1) }
            return ((contract == 250 ? 250 : points) + contract + bonus.0, 162 - points + bonus.1)
        }
        return (bonus.0, 160 + contract * coefficient + bonus.1)
    }
}
