import SwiftUI

struct CatFaceView: View {
    let size: CGFloat
    var hasCrown: Bool = false
    var isSilhouette: Bool = false
    var silhouetteColor: Color = Color.black.opacity(0.26)

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height

            if isSilhouette {
                let leftEar = Path { p in
                    p.move(to: CGPoint(x: w * 0.18, y: h * 0.42))
                    p.addLine(to: CGPoint(x: w * 0.12, y: h * 0.08))
                    p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.22))
                    p.closeSubpath()
                }
                context.fill(leftEar, with: .color(silhouetteColor))

                let rightEar = Path { p in
                    p.move(to: CGPoint(x: w * 0.82, y: h * 0.42))
                    p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.08))
                    p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.22))
                    p.closeSubpath()
                }
                context.fill(rightEar, with: .color(silhouetteColor))

                let headW = w * 0.86
                let headH = h * 0.76
                let headRect = CGRect(x: w * 0.5 - headW / 2, y: h * 0.56 - headH / 2, width: headW, height: headH)
                context.fill(Path(roundedRect: headRect, cornerRadius: w * 0.40), with: .color(silhouetteColor))
                return
            }

            let blackColor = Color(hex: 0x222226)
            let whiteColor = Color.white
            let pinkColor = Color(hex: 0xFFB6C1)
            let noseColor = Color(hex: 0xFF6584)
            let blushColor = Color(hex: 0xFF8DA1, alpha: 0.45)
            let whiskerColor = Color(hex: 0x4A4A4A)
            let whiskerStroke = StrokeStyle(lineWidth: max(1.0, w * 0.035), lineCap: .round)

            // 1. Ears
            let leftEar = Path { p in
                p.move(to: CGPoint(x: w * 0.18, y: h * 0.42))
                p.addLine(to: CGPoint(x: w * 0.12, y: h * 0.08))
                p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.22))
                p.closeSubpath()
            }
            context.fill(leftEar, with: .color(blackColor))

            let rightEar = Path { p in
                p.move(to: CGPoint(x: w * 0.82, y: h * 0.42))
                p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.08))
                p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.22))
                p.closeSubpath()
            }
            context.fill(rightEar, with: .color(blackColor))

            let leftInnerEar = Path { p in
                p.move(to: CGPoint(x: w * 0.22, y: h * 0.38))
                p.addLine(to: CGPoint(x: w * 0.17, y: h * 0.15))
                p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.24))
                p.closeSubpath()
            }
            context.fill(leftInnerEar, with: .color(pinkColor))

            let rightInnerEar = Path { p in
                p.move(to: CGPoint(x: w * 0.78, y: h * 0.38))
                p.addLine(to: CGPoint(x: w * 0.83, y: h * 0.15))
                p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.24))
                p.closeSubpath()
            }
            context.fill(rightInnerEar, with: .color(pinkColor))

            // 2. Head base
            let headW = w * 0.86
            let headH = h * 0.76
            let headRect = CGRect(x: w * 0.5 - headW / 2, y: h * 0.56 - headH / 2, width: headW, height: headH)
            context.fill(Path(roundedRect: headRect, cornerRadius: w * 0.40), with: .color(blackColor))

            // 3. White Muzzle / Blaze
            let muzzlePath = Path { p in
                p.move(to: CGPoint(x: w * 0.50, y: h * 0.36))
                p.addQuadCurve(to: CGPoint(x: w * 0.22, y: h * 0.62), control: CGPoint(x: w * 0.36, y: h * 0.46))
                p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.90), control: CGPoint(x: w * 0.20, y: h * 0.86))
                p.addQuadCurve(to: CGPoint(x: w * 0.78, y: h * 0.62), control: CGPoint(x: w * 0.80, y: h * 0.86))
                p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.36), control: CGPoint(x: w * 0.64, y: h * 0.46))
                p.closeSubpath()
            }
            context.fill(muzzlePath, with: .color(whiteColor))

            // 4. Eyes & Catchlights
            let eyeY = h * 0.50
            let leftEyeX = w * 0.34
            let rightEyeX = w * 0.66
            let eyeRadius = w * 0.11

            context.fill(
                Path(ellipseIn: CGRect(x: leftEyeX - eyeRadius, y: eyeY - eyeRadius, width: eyeRadius * 2, height: eyeRadius * 2)),
                with: .color(blackColor)
            )
            context.fill(
                Path(ellipseIn: CGRect(x: rightEyeX - eyeRadius, y: eyeY - eyeRadius, width: eyeRadius * 2, height: eyeRadius * 2)),
                with: .color(blackColor)
            )

            let c1 = eyeRadius * 0.44
            let c2 = eyeRadius * 0.22
            for eyeX in [leftEyeX, rightEyeX] {
                let p1 = CGPoint(x: eyeX - eyeRadius * 0.25, y: eyeY - eyeRadius * 0.25)
                context.fill(Path(ellipseIn: CGRect(x: p1.x - c1, y: p1.y - c1, width: c1 * 2, height: c1 * 2)), with: .color(whiteColor))
                let p2 = CGPoint(x: eyeX + eyeRadius * 0.28, y: eyeY + eyeRadius * 0.25)
                context.fill(Path(ellipseIn: CGRect(x: p2.x - c2, y: p2.y - c2, width: c2 * 2, height: c2 * 2)), with: .color(whiteColor))
            }

            // 5. Cheeks
            let blushW = w * 0.16
            let blushH = h * 0.10
            context.fill(
                Path(ellipseIn: CGRect(x: w * 0.22 - blushW / 2, y: h * 0.66 - blushH / 2, width: blushW, height: blushH)),
                with: .color(blushColor)
            )
            context.fill(
                Path(ellipseIn: CGRect(x: w * 0.78 - blushW / 2, y: h * 0.66 - blushH / 2, width: blushW, height: blushH)),
                with: .color(blushColor)
            )

            // 6. Nose
            let nosePath = Path { p in
                p.move(to: CGPoint(x: w * 0.46, y: h * 0.61))
                p.addLine(to: CGPoint(x: w * 0.54, y: h * 0.61))
                p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.66))
                p.closeSubpath()
            }
            context.fill(nosePath, with: .color(noseColor))

            // 7. Mouth (:3)
            let mouthStroke = StrokeStyle(lineWidth: max(1.2, w * 0.035), lineCap: .round)
            let mouthColor = Color(hex: 0x6A3B39)
            let mouthLeft = Path { p in
                p.move(to: CGPoint(x: w * 0.50, y: h * 0.66))
                p.addQuadCurve(to: CGPoint(x: w * 0.38, y: h * 0.71), control: CGPoint(x: w * 0.44, y: h * 0.74))
            }
            let mouthRight = Path { p in
                p.move(to: CGPoint(x: w * 0.50, y: h * 0.66))
                p.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.71), control: CGPoint(x: w * 0.56, y: h * 0.74))
            }
            context.stroke(mouthLeft, with: .color(mouthColor), style: mouthStroke)
            context.stroke(mouthRight, with: .color(mouthColor), style: mouthStroke)

            // 8. Whiskers
            let wy = h * 0.66
            let whiskers = Path { p in
                p.move(to: CGPoint(x: w * 0.20, y: wy - h * 0.02))
                p.addLine(to: CGPoint(x: w * 0.04, y: wy - h * 0.06))
                p.move(to: CGPoint(x: w * 0.20, y: wy + h * 0.04))
                p.addLine(to: CGPoint(x: w * 0.05, y: wy + h * 0.06))
                p.move(to: CGPoint(x: w * 0.80, y: wy - h * 0.02))
                p.addLine(to: CGPoint(x: w * 0.96, y: wy - h * 0.06))
                p.move(to: CGPoint(x: w * 0.80, y: wy + h * 0.04))
                p.addLine(to: CGPoint(x: w * 0.95, y: wy + h * 0.06))
            }
            context.stroke(whiskers, with: .color(whiskerColor), style: whiskerStroke)

            // 9. Optional Crown
            if hasCrown {
                let crownPath = Path { p in
                    p.move(to: CGPoint(x: w * 0.34, y: h * 0.22))
                    p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.08))
                    p.addLine(to: CGPoint(x: w * 0.42, y: h * 0.15))
                    p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.04))
                    p.addLine(to: CGPoint(x: w * 0.58, y: h * 0.15))
                    p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.08))
                    p.addLine(to: CGPoint(x: w * 0.66, y: h * 0.22))
                    p.closeSubpath()
                }
                context.fill(crownPath, with: .color(Color(hex: 0xFFD700)))
                context.stroke(crownPath, with: .color(Color(hex: 0xE6A800)), lineWidth: max(1.0, w * 0.03))
            }
        }
        .frame(width: size, height: size)
    }
}
