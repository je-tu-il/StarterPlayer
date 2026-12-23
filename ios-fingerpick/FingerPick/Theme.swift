import SwiftUI

/// L'identité de FingerPick : un tapis de jeu vert, du carton crème et des pions de couleur.
enum Theme {
    static let felt = Color(hex: "#0F4B3A")
    static let deep = Color(hex: "#0A382B")
    static let cream = Color(hex: "#FFF3D6")
    static let gold = Color(hex: "#FFC83D")
    static let ink = Color(hex: "#17211C")

    static func title(_ size: CGFloat) -> Font { .system(size: size, weight: .black, design: .rounded) }
}

/// Le pion en bois, présent à chaque étape : un joueur est toujours un pion.
nonisolated struct Pawn: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        path.addEllipse(in: CGRect(origin: point(0.32, 0), size: CGSize(width: rect.width * 0.36, height: rect.height * 0.36)))
        var body = Path()
        body.move(to: point(0.36, 0.30))
        body.addLine(to: point(0.08, 0.43))
        body.addQuadCurve(to: point(0.10, 0.60), control: point(-0.04, 0.55))
        body.addLine(to: point(0.30, 0.60))
        body.addLine(to: point(0.12, 0.88))
        body.addQuadCurve(to: point(0.20, 1), control: point(0.06, 1))
        body.addLine(to: point(0.40, 1))
        body.addQuadCurve(to: point(0.60, 1), control: point(0.50, 0.70))
        body.addLine(to: point(0.80, 1))
        body.addQuadCurve(to: point(0.88, 0.88), control: point(0.94, 1))
        body.addLine(to: point(0.70, 0.60))
        body.addLine(to: point(0.90, 0.60))
        body.addQuadCurve(to: point(0.92, 0.43), control: point(1.04, 0.55))
        body.addLine(to: point(0.64, 0.30))
        body.closeSubpath()
        return path.union(body)
    }
}

struct PawnIcon: View {
    let color: Color
    var size: CGFloat = 30

    var body: some View {
        Pawn().fill(color).frame(width: size, height: size).accessibilityHidden(true)
    }
}

/// Bouton principal, comme un jeton de carton posé sur le tapis.
struct TokenButton: ButtonStyle {
    var fill = Theme.gold
    var ink = Theme.ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.title(20))
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(fill, in: RoundedRectangle(cornerRadius: 16))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
