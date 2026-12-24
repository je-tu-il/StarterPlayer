import Foundation
import SwiftUI

/// Une bande d'amis gardée en mémoire : un toucher la remet autour de la table.
struct PlayerGroup: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var players: [Player]
}

/// Règles de la table : retrouver un profil connu, éviter les doublons, garder les groupes.
enum Roster {
    static let limit = 24

    static func same(_ first: String, _ second: String) -> Bool {
        first.compare(second, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
    }

    /// Un vrai prénom remplace d'abord un « Joueur 3 » avant d'agrandir la table.
    /// Une personne déjà venue retrouve son identité et sa couleur.
    static func adding(_ value: String, to players: [Player], profiles: [Player]) -> [Player] {
        let clean = String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !clean.isEmpty, !players.contains(where: { same($0.name, clean) }) else { return players }
        var result = players
        let known = profiles.first { same($0.name, clean) }
        let taken = Set(players.map(\.colorHex))
        var newcomer = Player.numbered(in: players)
        newcomer.name = clean
        if let known, !players.contains(where: { $0.id == known.id }) {
            newcomer = Player(id: known.id, name: known.name, colorHex: taken.contains(known.colorHex) ? newcomer.colorHex : known.colorHex)
        }
        if let index = result.firstIndex(where: { $0.name.hasPrefix("Joueur ") }) { result[index] = newcomer }
        else if result.count < limit { result.append(newcomer) }
        return result
    }

    static func remembering(_ players: [Player], in profiles: [Player]) -> [Player] {
        let real = players.filter { !$0.name.hasPrefix("Joueur ") }
        let others = profiles.filter { old in !real.contains { $0.id == old.id || same($0.name, old.name) } }
        return Array((real + others).prefix(60))
    }

    static func filled(_ players: [Player], to count: Int = 2) -> [Player] {
        var result = players
        while result.count < count { result.append(.numbered(in: result)) }
        return result
    }

    /// Le groupe déjà enregistré qui réunit exactement ces personnes, quel que soit l'ordre.
    static func group(for players: [Player], in groups: [PlayerGroup]) -> PlayerGroup? {
        groups.first { Set($0.players.map(\.id)) == Set(players.map(\.id)) }
    }

    /// Nom proposé : « Léa, Tom et 2 autres ».
    static func title(for players: [Player]) -> String {
        let names = players.map(\.name)
        guard names.count > 3 else { return names.joined(separator: ", ") }
        return names.prefix(2).joined(separator: ", ") + " et \(names.count - 2) autres"
    }

    static func decode<Value: Decodable>(_ data: Data) -> [Value] { (try? JSONDecoder().decode([Value].self, from: data)) ?? [] }
    static func encode<Value: Encodable>(_ values: [Value]) -> Data { (try? JSONEncoder().encode(values)) ?? Data() }

    static let groupsKey = "fingerpick.groups.v1"
    static let profilesKey = "fingerpick.profiles.v1"

    /// Reprend une seule fois l'ancien groupe unique et les anciens prénoms.
    static func migrate(_ defaults: UserDefaults = .standard) {
        if defaults.data(forKey: groupsKey) == nil, let old = defaults.data(forKey: "fingerpick.voiceGroup.v1") {
            let players: [Player] = decode(old)
            if players.count >= 2 { defaults.set(encode([PlayerGroup(name: title(for: players), players: players)]), forKey: groupsKey) }
        }
        if defaults.data(forKey: profilesKey) == nil, let old = defaults.data(forKey: "fingerpick.voiceNames.v1") {
            let names: [String] = decode(old)
            let profiles = names.enumerated().map { Player(name: $1, colorHex: AppPalette.hex(at: $0)) }
            if !profiles.isEmpty { defaults.set(encode(profiles), forKey: profilesKey) }
        }
    }
}
