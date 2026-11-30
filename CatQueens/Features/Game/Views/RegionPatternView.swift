import SwiftUI

struct RegionPatternView: View {
    let regionIndex: Int
    var patternColor: Color = Color.white.opacity(0.376)

    var body: some View {
        Canvas { context, size in
            let pattern = regionIndex % 9
            let w = size.width
            let h = size.height
            let stroke = StrokeStyle(lineWidth: 1.6, lineCap: .round)

            let clipPath = Path(roundedRect: CGRect(x: 0, y: 0, width: w, height: h), cornerRadius: 8)
            context.clip(to: clipPath)

            switch pattern {
            case 0:
                let rows = 3
                let cols = 3
                let dx = w / CGFloat(cols + 1)
                let dy = h / CGFloat(rows + 1)
                let r = max(1.8, w * 0.05)
                for rIdx in 1...rows {
                    for cIdx in 1...cols {
                        let cx = CGFloat(cIdx) * dx
                        let cy = CGFloat(rIdx) * dy
                        context.fill(
                            Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)),
                            with: .color(patternColor)
                        )
                    }
                }
            case 1:
                let step = max(8.0, w / 4.0)
                var d = -w
                let path = Path { p in
                    while d <= w + h {
                        p.move(to: CGPoint(x: d, y: 0))
                        p.addLine(to: CGPoint(x: d + h, y: h))
                        d += step
                    }
                }
                context.stroke(path, with: .color(patternColor), style: stroke)
            case 2:
                let step = max(9.0, w / 3.5)
                let path = Path { p in
                    var x = step
                    while x < w {
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: h))
                        x += step
                    }
                    var y = step
                    while y < h {
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: w, y: y))
                        y += step
                    }
                }
                context.stroke(path, with: .color(patternColor), style: stroke)
            case 3:
                let y1 = h * 0.35
                let y2 = h * 0.65
                let steps = max(16, Int(w))
                var p1 = Path()
                var p2 = Path()
                p1.move(to: CGPoint(x: 0, y: y1))
                p2.move(to: CGPoint(x: 0, y: y2))
                for i in 0...steps {
                    let x = (CGFloat(i) / CGFloat(steps)) * w
                    let sine = sin((x / w) * 2.0 * .pi * 2.0) * (h * 0.08)
                    p1.addLine(to: CGPoint(x: x, y: y1 + sine))
                    p2.addLine(to: CGPoint(x: x, y: y2 + sine))
                }
                context.stroke(p1, with: .color(patternColor), style: stroke)
                context.stroke(p2, with: .color(patternColor), style: stroke)
            case 4:
                let triSize = max(5.0, w * 0.16)
                let centers = [
                    CGPoint(x: w * 0.3, y: h * 0.35),
                    CGPoint(x: w * 0.7, y: h * 0.35),
                    CGPoint(x: w * 0.5, y: h * 0.75),
                ]
                for c in centers {
                    let tri = Path { p in
                        p.move(to: CGPoint(x: c.x, y: c.y - triSize / 2))
                        p.addLine(to: CGPoint(x: c.x + triSize / 2, y: c.y + triSize / 2))
                        p.addLine(to: CGPoint(x: c.x - triSize / 2, y: c.y + triSize / 2))
                        p.closeSubpath()
                    }
                    context.stroke(tri, with: .color(patternColor), style: stroke)
                }
            case 5:
                let step = h / 4.0
                let path = Path { p in
                    for i in 1...3 {
                        let y = CGFloat(i) * step
                        p.move(to: CGPoint(x: w * 0.15, y: y))
                        p.addLine(to: CGPoint(x: w * 0.85, y: y))
                    }
                }
                context.stroke(path, with: .color(patternColor), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
            case 6:
                let dSize = max(4.5, w * 0.13)
                let centers = [
                    CGPoint(x: w * 0.5, y: h * 0.28),
                    CGPoint(x: w * 0.26, y: h * 0.72),
                    CGPoint(x: w * 0.74, y: h * 0.72),
                ]
                for c in centers {
                    let diamond = Path { p in
                        p.move(to: CGPoint(x: c.x, y: c.y - dSize))
                        p.addLine(to: CGPoint(x: c.x + dSize, y: c.y))
                        p.addLine(to: CGPoint(x: c.x, y: c.y + dSize))
                        p.addLine(to: CGPoint(x: c.x - dSize, y: c.y))
                        p.closeSubpath()
                    }
                    context.stroke(diamond, with: .color(patternColor), style: stroke)
                }
            case 7:
                let pSize = max(3.5, w * 0.1)
                let centers = [
                    CGPoint(x: w * 0.32, y: h * 0.35),
                    CGPoint(x: w * 0.68, y: h * 0.35),
                    CGPoint(x: w * 0.5, y: h * 0.72),
                ]
                let path = Path { p in
                    for c in centers {
                        p.move(to: CGPoint(x: c.x - pSize, y: c.y))
                        p.addLine(to: CGPoint(x: c.x + pSize, y: c.y))
                        p.move(to: CGPoint(x: c.x, y: c.y - pSize))
                        p.addLine(to: CGPoint(x: c.x, y: c.y + pSize))
                    }
                }
                context.stroke(path, with: .color(patternColor), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))
            default:
                let r1 = w * 0.15
                let r2 = w * 0.32
                let cx = w / 2.0
                let cy = h / 2.0
                context.stroke(Path(ellipseIn: CGRect(x: cx - r1, y: cy - r1, width: r1 * 2, height: r1 * 2)), with: .color(patternColor), style: stroke)
                context.stroke(Path(ellipseIn: CGRect(x: cx - r2, y: cy - r2, width: r2 * 2, height: r2 * 2)), with: .color(patternColor), style: stroke)
            }
        }
    }
}
