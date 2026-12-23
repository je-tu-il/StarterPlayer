import SwiftUI

@main
struct FingerPickApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Theme.gold)
                .preferredColorScheme(.dark)
        }
    }
}
