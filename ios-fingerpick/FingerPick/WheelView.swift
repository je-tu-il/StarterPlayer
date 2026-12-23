import SwiftUI

enum WheelMath {
    /// Angle final pour que le joueur choisi soit sous le repère, après plusieurs tours vers l'avant.
    static func target(from angle: Double, index: Int, count: Int, jitter: Double = 0) -> Double {
        let step = 360 / Double(count)
        let offset = min(0.4, max(-0.4, jitter)) * step
        return (ceil(angle / 360) + 5) * 360 - Double(index) * step + offset
    }

    static func index(at angle: Double, count: Int) -> Int {
        let step = 360 / Double(count)
        let turned = (-angle).truncatingRemainder(dividingBy: 360)
        return Int((((turned + 360) / step).rounded())) % count
    }
}

struct WheelView: View {
    let players: [Player]
    let angle: Double

    var body: some View {
        ZStack {
            Circle().fill(Theme.cream)
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) / 2 - 14
                let step = 360 / Double(max(1, players.count))
                for (index, player) in players.enumerated() {
                    let heading = Double(index) * step - 90
                    var slice = Path()
                    slice.move(to: center)
                    slice.addArc(center: center, radius: radius, startAngle: .degrees(heading - step / 2),
                                 endAngle: .degrees(heading + step / 2), clockwise: false)
                    slice.closeSubpath()
                    context.fill(slice, with: .color(player.color))
                    context.stroke(slice, with: .color(Theme.cream), lineWidth: players.count > 16 ? 1.5 : 4)

                    var label = context
                    label.translateBy(x: center.x, y: center.y)
                    label.rotate(by: .degrees(heading))
                    let name = player.name.count > 10 ? String(player.name.prefix(9)) + "…" : player.name
                    // Le texte tient entre le bouton central et le pion, et dans l'épaisseur de la part.
                    let byWidth = radius * 0.55 / (CGFloat(max(4, name.count)) * 0.62)
                    let fontSize = max(10, min(24, byWidth, radius * CGFloat(step) / 360 * 1.7))
                    label.draw(Text(name).font(Theme.title(fontSize)).foregroundColor(Theme.ink),
                               at: CGPoint(x: radius * 0.6, y: 0))
                }
            }
            .rotationEffect(.degrees(angle))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
