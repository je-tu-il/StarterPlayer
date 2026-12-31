# Privacy Policy — FingerPick

**Effective Date:** December 31, 2026  
**Bundle Identifier:** `com.jetuil.fingerpick`  
**Publisher:** JeTuIl (Independent iOS Developer)

## 1. Overview
FingerPick is a board game companion app designed to pick the starting player and keep score locally on your iPhone or iPad. Your privacy is fundamental: **FingerPick collects zero personal data, uses zero third-party analytics SDKs, and displays zero advertisements.**

## 2. Data Stored on Your Device
All app data is stored exclusively on your device using Apple's local storage (`UserDefaults`):
- Player names and color choices
- Saved player groups and recent game selections
- Local draw history and active game score sheets
- Language preference (`FR` / `EN`)

None of this data ever leaves your device or is transmitted to any external server operated by us.

## 3. Microphone & Speech Recognition
FingerPick offers optional voice dictation so players can speak their first names around the table.
- Access to the microphone (`NSMicrophoneUsageDescription`) and speech recognition (`NSSpeechRecognitionUsageDescription`) is requested only when you explicitly tap the voice input button.
- FingerPick automatically prioritizes **on-device speech recognition** whenever supported by your iOS device and locale.
- No audio is recorded, saved, or uploaded to our servers.
- You can use the keyboard to enter player names at any time without granting microphone or speech permissions.

## 4. In-App Purchases (StoreKit 2)
Optional **FingerPick Pro** upgrades (`com.jetuil.fingerpick.pro.lifetime` and `com.jetuil.fingerpick.pro.monthly`) are processed exclusively by Apple through StoreKit 2. We never receive or store your payment details or Apple Account credentials.

## 5. Tracking & Privacy Manifest
- `NSPrivacyTracking`: `false`
- `NSPrivacyTrackingDomains`: none
- `NSPrivacyCollectedDataTypes`: none
- `NSPrivacyAccessedAPITypes`: `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1` — app-local state only)

## 6. Children's Privacy
FingerPick is suitable for all ages (4+) and does not knowingly collect any personal information from children or adults.

## 7. Contact
For privacy questions or support, please open an issue on the project repository or contact support@jetuil.app.
