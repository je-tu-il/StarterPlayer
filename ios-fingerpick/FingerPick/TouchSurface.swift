import SwiftUI
import UIKit

struct Finger: Identifiable, Equatable {
    let id: Int
    var location: CGPoint
}

/// Toute la surface écoute : un toucher lance la roue, plusieurs doigts posés deviennent le tirage au doigt.
struct TouchSurface: UIViewRepresentable {
    let onFingers: ([Finger]) -> Void
    let onTap: () -> Void

    func makeUIView(context: Context) -> TouchView {
        let view = TouchView()
        view.isMultipleTouchEnabled = true
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ view: TouchView, context: Context) {
        view.onFingers = onFingers
        view.onTap = onTap
    }

    final class TouchView: UIView {
        var onFingers: (([Finger]) -> Void)?
        var onTap: (() -> Void)?
        private var active: [ObjectIdentifier: Finger] = [:]
        private var nextID = 0
        private var mostFingers = 0

        private func report() { onFingers?(active.values.sorted { $0.id < $1.id }) }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches {
                active[ObjectIdentifier(touch)] = Finger(id: nextID, location: touch.location(in: self))
                nextID += 1
            }
            mostFingers = max(mostFingers, active.count)
            report()
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches { active[ObjectIdentifier(touch)]?.location = touch.location(in: self) }
            report()
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            lift(touches)
            if active.isEmpty {
                let single = mostFingers == 1
                mostFingers = 0
                nextID = 0
                if single { onTap?() }
            }
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
            lift(touches)
            if active.isEmpty { mostFingers = 0; nextID = 0 }
        }

        private func lift(_ touches: Set<UITouch>) {
            for touch in touches { active[ObjectIdentifier(touch)] = nil }
            report()
        }
    }
}
