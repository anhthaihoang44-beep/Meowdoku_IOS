import SwiftUI

private struct ConfettiPieceData {
    let x: Double
    let speed: Double
    let size: Double
    let color: Color
    let rotation: Double
    let rotationSpeed: Double
    let swingFreq: Double
    let swingAmp: Double
}

struct WinDialogView: View {
    let levelNumber: Int
    let score: Int
    let elapsedSeconds: Int
    let onNextLevel: () -> Void
    let onReplay: () -> Void

    @State private var startDate = Date()
    private let confetti: [ConfettiPieceData] = {
        let colors: [Color] = [
            Color(hex: 0xFF5252),
            Color(hex: 0x448AFF),
            Color(hex: 0xFFD740),
            Color(hex: 0x69F0AE),
            Color(hex: 0xFF7043),
            Color(hex: 0xE040FB),
        ]
        return (0..<40).map { index in
            ConfettiPieceData(
                x: Double.random(in: 0..<1),
                speed: 0.3 + Double.random(in: 0..<0.7),
                size: 7.0 + Double.random(in: 0..<7.0),
                color: colors[index % colors.count],
                rotation: Double.random(in: 0..<(2 * .pi)),
                rotationSpeed: Double.random(in: -3.0...3.0),
                swingFreq: 2.0 + Double.random(in: 0..<3.0),
                swingAmp: 0.05 + Double.random(in: 0..<0.08)
            )
        }
    }()

    var body: some View {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        let timeStr = String(format: "%d:%02d", minutes, seconds)

        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()

            TimelineView(.animation) { timeline in
                let elapsed = max(0, timeline.date.timeIntervalSince(startDate))
                let raysAngle = (elapsed.truncatingRemainder(dividingBy: 12.0) / 12.0) * 2.0 * .pi
                let confettiProgress = (elapsed.truncatingRemainder(dividingBy: 3.0) / 3.0)

                ZStack {
                    // 1. Rotating Sunburst Rays
                    Canvas { context, size in
                        let center = CGPoint(x: size.width / 2, y: size.height / 2)
                        let radius = size.width / 2
                        let count = 16
                        let sweep = (2.0 * .pi) / Double(count)

                        context.drawLayer { layer in
                            layer.translateBy(x: center.x, y: center.y)
                            layer.rotate(by: Angle(radians: raysAngle))
                            layer.translateBy(x: -center.x, y: -center.y)

                            for i in stride(from: 0, to: count, by: 2) {
                                let startAngle = Angle(radians: Double(i) * sweep)
                                let endAngle = Angle(radians: Double(i + 1) * sweep)
                                let ray = Path { p in
                                    p.move(to: center)
                                    p.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
                                    p.closeSubpath()
                                }
                                layer.fill(ray, with: .color(Color(hex: 0xFFD54F, alpha: 0.22)))
                            }
                        }
                    }
                    .frame(width: 420, height: 420)
                    .allowsHitTesting(false)

                    // 2. Falling Confetti
                    Canvas { context, size in
                        for c in confetti {
                            let y = ((confettiProgress * c.speed + c.x).truncatingRemainder(dividingBy: 1.0)) * (size.height + 40) - 20
                            let x = (c.x + sin(confettiProgress * 2.0 * .pi * c.swingFreq) * c.swingAmp) * size.width

                            context.drawLayer { layer in
                                layer.translateBy(x: x, y: y)
                                layer.rotate(by: Angle(radians: c.rotation + confettiProgress * 2.0 * .pi * c.rotationSpeed))
                                let rect = CGRect(x: -c.size / 2, y: -(c.size * 0.55) / 2, width: c.size, height: c.size * 0.55)
                                layer.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(c.color))
                            }
                        }
                    }
                    .allowsHitTesting(false)
                }
            }

            // 3. Central Celebration Card
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Text("Awesome!")
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(AppColors.accentOrange)
                        .shadow(color: Color(hex: 0xBF360C), radius: 2, x: 0, y: 3)
                        .padding(.bottom, 12)

                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(hex: 0xFFE082, alpha: 0.8),
                                        Color(hex: 0xFFCA28, alpha: 0.0),
                                    ],
                                    center: .center,
                                    startRadius: 4,
                                    endRadius: 52
                                )
                            )
                            .frame(width: 104, height: 104)

                        CatFaceView(size: 88, hasCrown: true)

                        Text("✨")
                            .font(.system(size: 22))
                            .offset(x: 42, y: -38)

                        Text("👍")
                            .font(.system(size: 24))
                            .offset(x: -42, y: 32)
                    }
                    .frame(width: 120, height: 120)
                    .padding(.bottom, 12)

                    Text("Tricky puzzle, but you\nsolved it beautifully!")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(Color(hex: 0x8D5B4C))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.bottom, 14)

                    HStack {
                        statColumn(label: "Score", value: "+\(score)", color: AppColors.scoreOrange)
                        Spacer()
                        Rectangle()
                            .fill(Color(hex: 0xFFCC80))
                            .frame(width: 1.5, height: 26)
                        Spacer()
                        statColumn(label: "Time", value: timeStr, color: Color(hex: 0x5C6BC0))
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Color(hex: 0xFFF3E0))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: 0xFFCC80), lineWidth: 1)
                    )
                    .padding(.bottom, 20)

                    Button {
                        SoundService.shared.playClick()
                        onNextLevel()
                    } label: {
                        Text("Next Level")
                            .font(.system(size: 20, weight: .black))
                            .tracking(0.5)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(AppColors.accentOrange)
                            .cornerRadius(28)
                            .shadow(color: AppColors.accentOrange.opacity(0.5), radius: 6, x: 0, y: 3)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 8)

                    Button {
                        SoundService.shared.playClick()
                        onReplay()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Replay")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: 0x9E9E9E))
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
                .padding(EdgeInsets(top: 28, leading: 24, bottom: 20, trailing: 24))
                .frame(width: 320)
                .background(AppColors.cardCream)
                .cornerRadius(32)
                .overlay(
                    RoundedRectangle(cornerRadius: 32)
                        .stroke(Color(hex: 0xFFE0B2), lineWidth: 3)
                )
                .shadow(color: Color.black.opacity(0.20), radius: 14, x: 0, y: 8)
                .shadow(color: AppColors.accentOrange.opacity(0.15), radius: 20)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear {
            startDate = Date()
            SoundService.shared.playWin()
        }
    }

    private func statColumn(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(AppColors.textMutedBrown)
            Text(value)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(color)
        }
    }
}
