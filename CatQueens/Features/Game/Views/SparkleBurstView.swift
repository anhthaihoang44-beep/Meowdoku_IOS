import SwiftUI

private struct StarParticleData {
    let angle: Double
    let speed: Double
    let size: Double
    let color: Color
    let rotationSpeed: Double
}

struct SparkleBurstView: View {
    let center: CGPoint
    let scoreText: String
    let onComplete: () -> Void

    @State private var startDate = Date()
    private let particles: [StarParticleData] = (0..<10).map { index in
        let angle = (Double(index) / 10.0) * 2.0 * .pi + Double.random(in: 0..<0.4)
        let speed = 35.0 + Double.random(in: 0..<45.0)
        let size = 10.0 + Double.random(in: 0..<12.0)
        let color: Color = index % 3 == 0
            ? .white
            : (index % 3 == 1 ? Color(hex: 0xFFD54F) : Color(hex: 0xFFB300))
        return StarParticleData(
            angle: angle,
            speed: speed,
            size: size,
            color: color,
            rotationSpeed: Double.random(in: -2.0...2.0)
        )
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = max(0, timeline.date.timeIntervalSince(startDate))
            let t = min(1.0, max(0.0, elapsed / 0.9))
            let ease = 1.0 - pow(1.0 - t, 3.0)
            let fadeOut = max(0.0, min(1.0, 1.0 - t))
            let scoreOffsetY = -50.0 * ease
            let scoreScale = 0.5 + 0.8 * min(1.0, t * 2.0)

            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    for p in particles {
                        let dist = p.speed * ease
                        let px = center.x + cos(p.angle) * dist
                        let py = center.y + sin(p.angle) * dist
                        let currentSize = p.size * (1.0 - t * 0.4)
                        let r = currentSize * 0.5
                        let inner = r * 0.28

                        context.drawLayer { layer in
                            layer.translateBy(x: px, y: py)
                            layer.rotate(by: Angle(radians: p.angle + p.rotationSpeed * t))

                            var star = Path()
                            for i in 0..<4 {
                                let a1 = Double(i) * .pi / 2.0
                                let a2 = a1 + .pi / 4.0
                                let outerPt = CGPoint(x: cos(a1) * r, y: sin(a1) * r)
                                let innerPt = CGPoint(x: cos(a2) * inner, y: sin(a2) * inner)
                                if i == 0 {
                                    star.move(to: outerPt)
                                } else {
                                    star.addLine(to: outerPt)
                                }
                                star.addLine(to: innerPt)
                            }
                            star.closeSubpath()
                            layer.fill(star, with: .color(p.color.opacity(fadeOut)))
                        }
                    }
                }

                Text(scoreText)
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(Color(hex: 0xE65100))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color(hex: 0xFFF8E1).opacity(0.95))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: 0xFFB300), lineWidth: 1.5)
                    )
                    .shadow(color: Color(hex: 0xFFB300).opacity(0.35), radius: 4, x: 0, y: 2)
                    .scaleEffect(scoreScale)
                    .opacity(min(1.0, fadeOut * 1.5))
                    .position(x: center.x, y: center.y + scoreOffsetY - 12)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            startDate = Date()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                onComplete()
            }
        }
    }
}
