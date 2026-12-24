import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

struct Finger: Identifiable, Equatable {
    let id: Int
    var location: CGPoint
}

/// Écoute toute la fenêtre : dès que deux doigts sont posés, où que ce soit, le tirage au doigt prend la main.
struct FingerCatcher: UIViewRepresentable {
    let enabled: Bool
    let onFingers: ([Finger]) -> Void
    let onTooMany: () -> Void

    func makeUIView(context: Context) -> AnchorView { AnchorView() }

    func updateUIView(_ view: AnchorView, context: Context) {
        view.recognizer.onFingers = onFingers
        view.recognizer.onTooMany = onTooMany
        view.recognizer.isEnabled = enabled
    }

    static func dismantleUIView(_ view: AnchorView, coordinator: ()) { view.detach() }

    final class AnchorView: UIView, UIGestureRecognizerDelegate {
        let recognizer = FingersRecognizer(target: nil, action: nil)

        override func didMoveToWindow() {
            super.didMoveToWindow()
            detach()
            isUserInteractionEnabled = false
            recognizer.delegate = self
            window?.addGestureRecognizer(recognizer)
            window?.isMultipleTouchEnabled = true
        }

        func detach() { recognizer.view?.removeGestureRecognizer(recognizer) }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
    }
}

final class FingersRecognizer: UIGestureRecognizer {
    /// Un iPhone suit cinq doigts. Au sixième, iOS annule tous les touchers d'un coup : c'est ce signal qu'on lit.
    static let maximum = 5
    var onFingers: (([Finger]) -> Void)?
    var onTooMany: (() -> Void)?
    private var active: [ObjectIdentifier: Finger] = [:]
    private var nextID = 0

    private func report() {
        let fingers = active.values.sorted { $0.id < $1.id }
        onFingers?(fingers)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches {
            active[ObjectIdentifier(touch)] = Finger(id: nextID, location: touch.location(in: nil))
            nextID += 1
        }
        if active.count > Self.maximum { fail(); return }
        guard active.count >= 2 else { return }
        if state == .possible { state = .began }
        report()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches { active[ObjectIdentifier(touch)]?.location = touch.location(in: nil) }
        guard state == .began || state == .changed else { return }
        state = .changed
        report()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches { active[ObjectIdentifier(touch)] = nil }
        let drawing = state == .began || state == .changed
        if drawing { report() }
        if active.isEmpty { state = drawing ? .ended : .failed }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        if active.count >= Self.maximum { fail(); return }
        for touch in touches { active[ObjectIdentifier(touch)] = nil }
        report()
        if active.isEmpty { state = .cancelled }
    }

    private func fail() {
        active = [:]
        state = state == .possible ? .failed : .cancelled
        report()
        onTooMany?()
    }

    override func reset() {
        super.reset()
        active = [:]
        nextID = 0
    }
}
