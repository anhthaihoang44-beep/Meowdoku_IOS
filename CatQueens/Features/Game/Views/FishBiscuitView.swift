import SwiftUI

struct FishBiscuitView: View {
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height

            let bodyPath = Path { p in
                p.move(to: CGPoint(x: w * 0.15, y: h * 0.5))
                p.addQuadCurve(to: CGPoint(x: w * 0.70, y: h * 0.30), control: CGPoint(x: w * 0.35, y: h * 0.05))
                p.addLine(to: CGPoint(x: w * 0.95, y: h * 0.10))
                p.addQuadCurve(to: CGPoint(x: w * 0.95, y: h * 0.90), control: CGPoint(x: w * 0.85, y: h * 0.50))
                p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.70))
                p.addQuadCurve(to: CGPoint(x: w * 0.15, y: h * 0.50), control: CGPoint(x: w * 0.35, y: h * 0.95))
                p.closeSubpath()
            }

            context.fill(bodyPath, with: .color(Color(hex: 0xFFB300)))
            context.stroke(bodyPath, with: .color(Color(hex: 0xE68A00)), lineWidth: 1.2)

            let eyeR = w * 0.05
            context.fill(
                Path(ellipseIn: CGRect(x: w * 0.30 - eyeR, y: h * 0.40 - eyeR, width: eyeR * 2, height: eyeR * 2)),
                with: .color(Color(hex: 0x4E342E))
            )

            let detailStroke = StrokeStyle(lineWidth: 1.0, lineCap: .round)
            let detailColor = Color(hex: 0x5D4037)
            let smile = Path { p in
                p.move(to: CGPoint(x: w * 0.18, y: h * 0.55))
                p.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.58), control: CGPoint(x: w * 0.24, y: h * 0.65))
            }
            let fin = Path { p in
                p.move(to: CGPoint(x: w * 0.48, y: h * 0.50))
                p.addQuadCurve(to: CGPoint(x: w * 0.46, y: h * 0.70), control: CGPoint(x: w * 0.56, y: h * 0.65))
            }
            context.stroke(smile, with: .color(detailColor), style: detailStroke)
            context.stroke(fin, with: .color(detailColor), style: detailStroke)
        }
        .frame(width: size * 1.3, height: size)
    }
}
