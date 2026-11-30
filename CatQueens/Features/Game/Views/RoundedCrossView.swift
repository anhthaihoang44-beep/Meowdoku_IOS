import SwiftUI

struct RoundedCrossView: View {
    let color: Color
    var size: CGFloat = 24
    var strokeRatio: CGFloat = 0.26

    var body: some View {
        Canvas { context, canvasSize in
            let strokeWidth = canvasSize.width * strokeRatio
            let padding = strokeWidth * 0.55
            let path = Path { p in
                p.move(to: CGPoint(x: padding, y: padding))
                p.addLine(to: CGPoint(x: canvasSize.width - padding, y: canvasSize.height - padding))
                p.move(to: CGPoint(x: canvasSize.width - padding, y: padding))
                p.addLine(to: CGPoint(x: padding, y: canvasSize.height - padding))
            }
            context.stroke(
                path,
                with: .color(color),
                style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
            )
        }
        .frame(width: size, height: size)
    }
}
