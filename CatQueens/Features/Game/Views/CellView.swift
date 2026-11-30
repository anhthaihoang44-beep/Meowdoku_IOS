import SwiftUI

struct CellView: View {
    let pos: CellPos
    let n: Int
    let regionColor: Color
    let regionIndex: Int
    let showPattern: Bool
    let mark: CellMark
    let isGiven: Bool
    let isError: Bool
    let errorKey: Int
    let isHighlighted: Bool

    @State private var shakePhase: CGFloat = 0
    @State private var markScale: CGFloat = 1.0

    var body: some View {
        let radius: CGFloat = n <= 5 ? 12 : (n <= 7 ? 10 : 7)
        let bgColor = isError ? Color(hex: 0xFFCDD2) : regionColor
        let borderColor: Color = isError
            ? Color(hex: 0xD32F2F)
            : (isHighlighted ? Color(hex: 0xFF9800) : Color.white.opacity(0.35))
        let borderWidth: CGFloat = (isError || isHighlighted) ? 2.5 : 1.2

        ZStack {
            if showPattern {
                RegionPatternView(regionIndex: regionIndex)
            }

            markContent
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(bgColor)
        .cornerRadius(radius)
        .overlay(
            RoundedRectangle(cornerRadius: radius)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .shadow(
            color: isHighlighted
                ? Color(hex: 0xFF9800).opacity(0.6)
                : (isError ? Color(hex: 0xD32F2F).opacity(0.4) : Color.clear),
            radius: (isHighlighted || isError) ? 6 : 0
        )
        .modifier(ShakeEffect(animatableData: shakePhase))
        .animation(.easeInOut(duration: 0.18), value: isError)
        .onChange(of: errorKey) { _ in
            if isError {
                shakePhase = 0
                withAnimation(.linear(duration: 0.4)) {
                    shakePhase = 1
                }
            }
        }
        .onChange(of: mark) { newMark in
            if newMark == .empty {
                markScale = 1.0
            } else if newMark == .queen {
                markScale = 0.2
                withAnimation(.interpolatingSpring(stiffness: 200, damping: 12)) {
                    markScale = 1.0
                }
            } else {
                markScale = 0.25
                withAnimation(.easeOut(duration: 0.2)) {
                    markScale = 1.0
                }
            }
        }
    }

    @ViewBuilder
    private var markContent: some View {
        switch mark {
        case .queen:
            let catSize: CGFloat = n <= 5 ? 38 : (n <= 7 ? 30 : 24)
            CatFaceView(size: catSize, hasCrown: isGiven)
                .scaleEffect(markScale)
        case .xMark:
            let xSize: CGFloat = n <= 5 ? 26 : (n <= 7 ? 20 : 16)
            RoundedCrossView(color: Color(hex: 0xFF6E40), size: xSize)
                .scaleEffect(markScale)
        case .autoXMark:
            let xSize: CGFloat = n <= 5 ? 26 : (n <= 7 ? 20 : 16)
            RoundedCrossView(color: .white, size: xSize)
                .scaleEffect(markScale)
        case .empty:
            EmptyView()
        }
    }
}

private struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let t = animatableData
        let dx: CGFloat = (t > 0 && t < 1) ? sin(t * 5.0 * .pi) * (1.0 - t) * 8.0 : 0.0
        return ProjectionTransform(CGAffineTransform(translationX: dx, y: 0))
    }
}
