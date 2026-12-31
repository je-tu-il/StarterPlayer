import Combine
import Foundation
import StoreKit
import SwiftUI

// MARK: - StoreKit 2 Manager

@MainActor
final class FingerPickStore: ObservableObject {
    static let lifetimeProductID = "com.jetuil.fingerpick.pro.lifetime"
    static let monthlyProductID = "com.jetuil.fingerpick.pro.monthly"
    static let productIDs = [lifetimeProductID, monthlyProductID]

    @Published private(set) var products: [StoreKit.Product] = []
    @Published private(set) var isPro = false
    @Published private(set) var isLoading = false
    @Published var statusMessage: String?

    enum StoreVerificationError: Error {
        case failedVerification
    }

    func product(for id: String) -> StoreKit.Product? {
        products.first { $0.id == id }
    }

    func displayPrice(for id: String, isEnglish: Bool) -> String {
        if let product = product(for: id) {
            return product.displayPrice
        }
        if id == Self.lifetimeProductID {
            return isEnglish ? "€4.99" : "4,99 €"
        }
        return isEnglish ? "€1.99" : "1,99 €"
    }

    func loadProducts() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await StoreKit.Product.products(for: Self.productIDs)
            products = loaded.sorted { $0.id < $1.id }
        } catch {
            // Fallback pricing remains visible when offline or unconfigured.
        }
        await refreshEntitlements()
    }

    func listenForTransactions() async {
        for await result in StoreKit.Transaction.updates {
            if let transaction = try? verify(result) {
                await transaction.finish()
                await refreshEntitlements()
            }
        }
    }

    func refreshEntitlements() async {
        var unlocked = false
        for await result in StoreKit.Transaction.currentEntitlements {
            if let transaction = try? verify(result),
               Self.productIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                unlocked = true
            }
        }
        isPro = unlocked
    }

    func purchase(productID: String, isEnglish: Bool) async {
        statusMessage = nil
        if product(for: productID) == nil {
            await loadProducts()
        }
        guard let target = product(for: productID) else {
            statusMessage = isEnglish
                ? "App Store products are currently unavailable. Check your connection and try again."
                : "Les offres App Store sont momentanément indisponibles. Vérifiez votre connexion et réessayez."
            return
        }

        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await target.purchase()
            switch result {
            case .success(let verification):
                let transaction = try verify(verification)
                await transaction.finish()
                await refreshEntitlements()
                statusMessage = isEnglish ? "Thank you! FingerPick Pro is now active." : "Merci ! FingerPick Pro est activé."
            case .userCancelled:
                break
            case .pending:
                statusMessage = isEnglish
                    ? "Purchase pending approval."
                    : "Achat en attente de validation."
            @unknown default:
                break
            }
        } catch {
            statusMessage = isEnglish
                ? "Purchase could not be completed. Please try again."
                : "L'achat n'a pas pu être finalisé. Veuillez réessayer."
        }
    }

    func restorePurchases(isEnglish: Bool) async {
        statusMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await StoreKit.AppStore.sync()
            await refreshEntitlements()
            statusMessage = isPro
                ? (isEnglish ? "Purchases restored. FingerPick Pro is active." : "Achats restaurés. FingerPick Pro est actif.")
                : (isEnglish ? "No previous FingerPick Pro purchase found." : "Aucun achat FingerPick Pro précédent trouvé.")
        } catch {
            statusMessage = isEnglish
                ? "Could not restore purchases right now."
                : "Impossible de restaurer les achats pour le moment."
        }
    }

    private func verify<T>(_ result: StoreKit.VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreVerificationError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

// MARK: - Settings & Legal Sheet

struct FingerPickSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("fingerpick.language.v1") private var language = "fr"
    @StateObject private var store = FingerPickStore()

    private var isEnglish: Bool { language == "en" }

    private var appVersion: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.2.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "4"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                proSection
                languageSection
                trademarkSection
                legalSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.felt.ignoresSafeArea())
            .navigationTitle(isEnglish ? "Settings & Pro" : "Réglages & Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isEnglish ? "Done" : "Fermer") { dismiss() }
                        .foregroundStyle(Theme.gold)
                }
            }
        }
        .task {
            await store.loadProducts()
        }
        .task {
            await store.listenForTransactions()
        }
    }

    private var proSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("FingerPick Pro", systemImage: "crown.fill")
                        .font(Theme.title(20))
                        .foregroundStyle(Theme.gold)
                    Spacer()
                    if store.isPro {
                        Text(isEnglish ? "ACTIVE" : "ACTIF")
                            .font(.caption.weight(.black))
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.gold, in: Capsule())
                    }
                }

                Text(isEnglish
                     ? "Support independent development and unlock unlimited saved player groups, full score sheet backups, and all upcoming game skins."
                     : "Soutenez le développement indépendant et débloquez les groupes de joueurs illimités, la sauvegarde complète des feuilles de score et tous les futurs thèmes de jeux.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Theme.cream.opacity(0.9))

                if !store.isPro {
                    Button {
                        Task { await store.purchase(productID: FingerPickStore.lifetimeProductID, isEnglish: isEnglish) }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(isEnglish ? "Lifetime Unlock" : "Accès à vie")
                                    .font(Theme.title(16))
                                Text(isEnglish ? "One-time purchase, no renewal" : "Achat unique, sans renouvellement")
                                    .font(.caption)
                                    .opacity(0.8)
                            }
                            Spacer()
                            Text(store.displayPrice(for: FingerPickStore.lifetimeProductID, isEnglish: isEnglish))
                                .font(Theme.title(17))
                        }
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(Theme.gold, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isLoading)

                    Button {
                        Task { await store.purchase(productID: FingerPickStore.monthlyProductID, isEnglish: isEnglish) }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(isEnglish ? "Monthly Pro" : "Pro Mensuel")
                                    .font(Theme.title(16))
                                Text(isEnglish ? "Flexible monthly subscription" : "Abonnement mensuel sans engagement")
                                    .font(.caption)
                                    .opacity(0.8)
                            }
                            Spacer()
                            Text("\(store.displayPrice(for: FingerPickStore.monthlyProductID, isEnglish: isEnglish))\(isEnglish ? "/mo" : "/mois")")
                                .font(Theme.title(17))
                        }
                        .foregroundStyle(Theme.cream)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(Theme.felt, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.gold.opacity(0.6), lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isLoading)
                }

                Button {
                    Task { await store.restorePurchases(isEnglish: isEnglish) }
                } label: {
                    HStack {
                        Spacer()
                        if store.isLoading {
                            ProgressView().tint(Theme.gold)
                        } else {
                            Text(isEnglish ? "Restore Purchases" : "Restaurer les achats")
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundStyle(Theme.gold)
                        }
                        Spacer()
                    }
                    .frame(minHeight: 36)
                }
                .buttonStyle(.plain)
                .disabled(store.isLoading)

                if let status = store.statusMessage {
                    Text(status)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.gold)
                }

                Text(isEnglish
                     ? "Monthly subscription renews automatically unless cancelled at least 24 hours before the end of the current period. Payment is charged to your Apple ID account. Manage or cancel anytime in iOS Settings > Apple Account > Subscriptions. Lifetime unlock is a one-time non-consumable purchase."
                     : "L'abonnement mensuel se renouvelle automatiquement sauf annulation au moins 24 h avant la fin de la période en cours. Le paiement est facturé sur votre compte Apple. Gérez ou annulez à tout moment dans Réglages iOS > Compte Apple > Abonnements. L'accès à vie est un achat unique sans renouvellement.")
                    .font(.caption2)
                    .foregroundStyle(Theme.cream.opacity(0.7))
            }
            .padding(.vertical, 6)
            .listRowBackground(Theme.deep)
        }
    }

    private var languageSection: some View {
        Section {
            Picker(isEnglish ? "Language" : "Langue", selection: $language) {
                Text("Français").tag("fr")
                Text("English").tag("en")
            }
            .pickerStyle(.segmented)
            .listRowBackground(Theme.deep)
        } header: {
            Text(isEnglish ? "Language & Voice Dictation" : "Langue & dictée vocale")
                .foregroundStyle(Theme.cream.opacity(0.8))
        }
    }

    private var trademarkSection: some View {
        Section {
            Text(isEnglish
                 ? "Game names mentioned are trademarks of their respective owners. FingerPick is not affiliated with any publisher."
                 : "Les noms de jeux cités sont des marques de leurs propriétaires respectifs. FingerPick n'est affilié à aucun éditeur.")
                .font(.footnote)
                .foregroundStyle(Theme.cream.opacity(0.85))
                .listRowBackground(Theme.deep)
        } header: {
            Text(isEnglish ? "Trademarks" : "Mentions de marques")
                .foregroundStyle(Theme.cream.opacity(0.8))
        }
    }

    private var legalSection: some View {
        Section {
            NavigationLink {
                FingerPickLegalView(isEnglish: isEnglish)
            } label: {
                Label(
                    isEnglish ? "Privacy Policy & Terms of Use" : "Confidentialité & Conditions d'utilisation",
                    systemImage: "hand.raised.fill"
                )
                .foregroundStyle(Theme.cream)
            }
            .listRowBackground(Theme.deep)

            HStack {
                Text("Version")
                    .foregroundStyle(Theme.cream.opacity(0.8))
                Spacer()
                Text(appVersion)
                    .foregroundStyle(Theme.cream.opacity(0.65))
            }
            .font(.footnote)
            .listRowBackground(Theme.deep)
        } header: {
            Text(isEnglish ? "Legal & About" : "Légal & À propos")
                .foregroundStyle(Theme.cream.opacity(0.8))
        }
    }
}

private struct FingerPickLegalView: View {
    let isEnglish: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Group {
                    Text(isEnglish ? "Privacy Policy" : "Politique de confidentialité")
                        .font(Theme.title(22))
                        .foregroundStyle(Theme.gold)

                    Text(isEnglish
                         ? "FingerPick is designed to work 100% locally on your device. We do not collect, store, sell, or share any personal data, analytics, or advertising identifiers."
                         : "FingerPick est conçu pour fonctionner à 100 % localement sur votre appareil. Nous ne collectons, ne stockons, ne vendons et ne partageons aucune donnée personnelle, analytique ou identifiant publicitaire.")

                    Text(isEnglish
                         ? "• Local storage: Player names, groups, draw history, and score sheets are stored exclusively on your device via UserDefaults.\n• Microphone & Speech Recognition: Used strictly when you tap the voice input button to transcribe player names. On-device recognition is preferred whenever supported by iOS. No audio recordings are saved or sent to our servers.\n• Purchases: Optional FingerPick Pro purchases are processed exclusively by Apple via StoreKit 2."
                         : "• Stockage local : Les prénoms, groupes, historiques de tirage et feuilles de score sont enregistrés uniquement sur votre appareil via UserDefaults.\n• Microphone & reconnaissance vocale : Utilisés uniquement lorsque vous appuyez sur le bouton vocal pour dicter les prénoms. La reconnaissance locale sur l'appareil est privilégiée dès qu'iOS la prend en charge. Aucun enregistrement audio n'est conservé ni envoyé sur nos serveurs.\n• Achats : Les achats optionnels FingerPick Pro sont gérés exclusivement par Apple via StoreKit 2.")
                }

                Divider().overlay(Theme.cream.opacity(0.25))

                Group {
                    Text(isEnglish ? "Terms of Use" : "Conditions d'utilisation")
                        .font(Theme.title(22))
                        .foregroundStyle(Theme.gold)

                    Text(isEnglish
                         ? "FingerPick provides a random starting-player picker and generic scorekeeping sheets for tabletop and card games. All game titles referenced in the catalog belong to their respective trademark holders; FingerPick is an independent companion tool with no affiliation or endorsement."
                         : "FingerPick propose un sélecteur aléatoire de premier joueur et des feuilles de score pour jeux de société et de cartes. Tous les noms de jeux mentionnés dans le catalogue appartiennent à leurs détenteurs de marques respectifs ; FingerPick est un outil compagnon indépendant sans affiliation ni partenariat.")

                    Text(isEnglish
                         ? "In-app purchases and auto-renewable subscriptions are governed by Apple's Standard Licensed Application End User License Agreement (EULA). Subscriptions auto-renew unless cancelled at least 24 hours before renewal in your Apple Account settings."
                         : "Les achats intégrés et abonnements à renouvellement automatique sont régis par le contrat de licence standard d'Apple (EULA). Les abonnements se renouvellent automatiquement sauf annulation au moins 24 h avant l'échéance dans les réglages de votre compte Apple.")
                }
            }
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(Theme.cream)
            .padding(20)
        }
        .background(Theme.felt.ignoresSafeArea())
        .navigationTitle(isEnglish ? "Privacy & Terms" : "Confidentialité & CGU")
        .navigationBarTitleDisplayMode(.inline)
    }
}
