import SwiftUI

struct CatProgressBarView: View {
    let n: Int
    let completedRegions: Set<Int>
    let regionColors: [Color]

    var body: some View {
        let catSize: CGFloat = n <= 5 ? 26 : (n <= 7 ? 20 : 15)
        let horizontalMargin: CGFloat = n >= 8 ? 10 : 20
        let horizontalPadding: CGFloat = n >= 8 ? 6 : 14
        let innerPadding: CGFloat = n >= 8 ? 3 : 5

        HStack(spacing: 0) {
            ForEach(0..<n, id: \.self) { regionIdx in
                let isCompleted = completedRegions.contains(regionIdx)
                let color = regionColors[regionIdx % regionColors.count]

                ZStack {
                    if isCompleted {
                        CatFaceView(size: catSize)
                    } else {
                        CatFaceView(
                            size: catSize,
                            isSilhouette: true,
                            silhouetteColor: color.opacity(0.40)
                        )
                    }
                }
                .padding(innerPadding)
                .background(
                    Circle()
                        .fill(isCompleted ? color.opacity(0.28) : Color.gray.opacity(0.08))
                )
                .overlay(
                    Circle()
                        .stroke(
                            isCompleted ? color : Color.gray.opacity(0.30),
                            lineWidth: isCompleted ? 2.2 : 1.0
                        )
                )
                .shadow(
                    color: isCompleted ? color.opacity(0.40) : Color.clear,
                    radius: isCompleted ? 4 : 0
                )
                .scaleEffect(isCompleted ? 1.15 : 1.0)
                .animation(.interpolatingSpring(stiffness: 180, damping: 12), value: isCompleted)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.95))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        .padding(.horizontal, horizontalMargin)
        .padding(.vertical, 4)
    }
}
