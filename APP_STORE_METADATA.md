# App Store Metadata — FingerPick

- **Bundle ID:** `com.jetuil.fingerpick`
- **Version:** `1.2.0` (Build `4`)
- **Primary Category:** Games → Board (Secondary: Utilities)
- **Age Rating:** 4+
- **Price:** Free with optional In-App Purchases (**FingerPick Pro**)

---

## StoreKit 2 Product IDs

| Product ID | Type | Price (EUR) | Reference Name |
|---|---|---|---|
| `com.jetuil.fingerpick.pro.lifetime` | Non-Consumable | €4.99 | FingerPick Pro — Lifetime |
| `com.jetuil.fingerpick.pro.monthly` | Auto-Renewable Subscription (1 Month) | €1.99 / mo | FingerPick Pro — Monthly |

---

## French Listing (FR)

**Nom (30 car. max):** `FingerPick : Qui commence ?`  
**Sous-titre (30 car. max):** `Tirage au doigt & feuilles`  
**Texte promotionnel (170 car. max):**  
Posez vos doigts ou tournez la roue pour désigner qui commence, puis comptez les points sur plus de 50 feuilles de score (Skyjo, Yams, Skull King, Belote, Tarot...).

**Description (FR):**  
Fini les débats de début de partie et les feuilles volantes qui se perdent ! **FingerPick** réunit sur votre iPhone tout ce qu'il faut pour vos soirées jeux de société.

**3 façons instantanées de choisir qui commence :**
- **Tirage au doigt (multi-touch)** : posez chacun un doigt sur l'écran, compte à rebours 3-2-1, la couleur gagnante éclate à l'écran.
- **Roue des joueurs** : idéale à 6 joueurs et plus, avec réorganisation automatique de l'ordre autour de la table.
- **Dictée vocale rapide** : dites vos prénoms à voix haute ou sélectionnez vos groupes enregistrés en un geste.

**Feuilles de score dédiées :**
- Feuilles spécialisées : Yams / Yahtzee (bonus 63 pts automatique), Skull King (paris, plis, Kraken et bonus), Skyjo, Uno, Belote, Tarot, 6 qui prend, Catan, et des dizaines de modèles prêts à l'emploi.
- Sauvegarde automatique locale : ne perdez jamais une partie en cours.
- 100 % hors ligne, sans compte, sans pub, sans tracking.

**FingerPick Pro (optionnel) :**  
Soutenez le développement indépendant et débloquez les groupes illimités, les sauvegardes complètes et tous les thèmes futurs (4,99 € à vie ou 1,99 €/mois).

*Mention légale : Les noms de jeux cités sont des marques de leurs propriétaires respectifs. FingerPick n'est affilié à aucun éditeur.*

**Mots-clés (100 car. max):**  
`qui commence,tirage doigt,roue,feuille score,yams,skyjo,skull king,belote,tarot,jeux societe,des`

---

## English Listing (EN)

**Name (30 chars max):** `FingerPick: First Player & Score` *(or `FingerPick: Board Game Score`)*  
**Subtitle (30 chars max):** `Touch Picker, Wheel & Sheets`  
**Promotional Text (170 chars max):**  
Pick who goes first with multi-touch fingers or a spinning wheel, then track scores across 50+ board & card game sheets — 100% offline, zero ads.

**Description (EN):**  
Stop arguing over who starts and ditch the scrap paper! **FingerPick** is the fast, tactile board game companion built for game night.

**Pick the starting player in seconds:**
- **Multi-Touch Finger Picker**: Everyone puts a finger on the screen; after a quick 3-2-1 countdown, one player lights up as the starter.
- **Spinning Wheel**: Perfect for large groups (6+ players), automatically rotating table order around the winner.
- **Voice Name Entry & Saved Groups**: Speak player names aloud or load your regular Friday-night group in one tap.

**Ready-to-play Score Sheets:**
- Dedicated calculators for Yahtzee/Yams (automatic 63-pt upper bonus), Skull King (bids, tricks & bonuses), Skyjo, Uno, Tarot, Belote, and dozens of customizable score templates.
- Auto-saved locally so you never lose a match mid-game.
- 100% offline, no account required, no ads, no tracking.

**FingerPick Pro (optional):**  
Unlock unlimited saved groups, full score backups, and all upcoming game skins (€4.99 lifetime or €1.99/month).

*Disclaimer: Game names mentioned are trademarks of their respective owners. FingerPick is not affiliated with any publisher.*

**Keywords (100 chars max):**  
`first player,finger picker,chooser,board game,scorekeeper,yahtzee,skull king,skyjo,wheel,tabletop`

---

## App Review Notes
- **Voice Dictation:** Uses `SFSpeechRecognizer` with automatic fallback to `Locale.current` and graceful non-blocking behavior when on-device recognition or microphone hardware is unavailable (e.g. Simulator). Users can always add players via the `+` keyboard button.
- **Trademarks:** A clear trademark non-affiliation disclaimer is displayed inside Settings & Pro (`gearshape.fill` icon on the home screen).
- **In-App Purchases:** Uses StoreKit 2 with both non-consumable Lifetime and auto-renewable Monthly options, a visible Restore Purchases button, and full auto-renewal disclosure.

---

## TikTok & Apple Search Ads Hooks
1. **TikTok Hook (FR):** *"POV : vous passez 10 minutes à débattre de qui commence au Skyjo… alors que cette app règle ça en 3 secondes avec vos doigts."*
2. **TikTok Hook (EN):** *"Stop grabbing a pen for game night — put your fingers on the screen to pick who goes first, then jump straight into the score sheet."*
3. **Apple Search Ads Exact Keywords:** `score tracker board game`, `who goes first app`, `finger chooser`, `feuille de score yams`, `compteur de points skyjo`.
