import SwiftUI

struct RuleCardsView: View {
    var body: some View {
        HStack(spacing: 8) {
            ruleCard(text: "1 cat per color") {
                mini3x3(
                    centerColor: Color(hex: 0xF8B4D0),
                    otherColor: Color(hex: 0x6BBBE8),
                    isCenterCat: true,
                    otherCrossColor: nil
                )
            }
            ruleCard(text: "1 cat per row & col") {
                mini3x3(
                    centerColor: Color(hex: 0xE5BB43),
                    otherColor: Color(hex: 0xE0D7CE),
                    isCenterCat: true,
                    otherCrossColor: .white
                )
            }
            ruleCard(text: "Cats cannot touch") {
                mini3x3(
                    centerColor: Color(hex: 0xA9D893),
                    otherColor: Color(hex: 0xE0D7CE),
                    isCenterCat: true,
                    otherCrossColor: Color(hex: 0xFF6E40)
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }

    private func ruleCard<Content: View>(text: String, @ViewBuilder miniGrid: () -> Content) -> some View {
        VStack(spacing: 4) {
            miniGrid()
            Text(text)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(AppColors.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .background(Color.white.opacity(0.90))
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
    }

    private func mini3x3(
        centerColor: Color,
        otherColor: Color,
        isCenterCat: Bool,
        otherCrossColor: Color?
    ) -> some View {
        VStack(spacing: 1.5) {
            ForEach(0..<3, id: \.self) { r in
                HStack(spacing: 1.5) {
                    ForEach(0..<3, id: \.self) { c in
                        let isCenter = (r == 1 && c == 1)
                        ZStack {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(isCenter ? centerColor : otherColor)
                            if isCenter && isCenterCat {
                                CatFaceView(size: 9)
                            } else if !isCenter, let crossColor = otherCrossColor {
                                RoundedCrossView(color: crossColor, size: 7, strokeRatio: 0.30)
                            }
                        }
                        .frame(width: 11.5, height: 11.5)
                    }
                }
            }
        }
        .frame(width: 38, height: 38)
    }
}
