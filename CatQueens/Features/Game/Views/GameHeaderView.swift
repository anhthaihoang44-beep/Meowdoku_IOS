import SwiftUI

struct GameHeaderView: View {
    let levelNumber: Int
    let score: Int
    let lives: Int
    let maxLives: Int
    let onBack: () -> Void
    let onSettings: () -> Void

    @State private var scorePopScale: CGFloat = 1.0

    var body: some View {
        HStack {
            circleButton(systemName: "arrow.backward", action: onBack)

            Spacer()

            VStack(spacing: 1) {
                Text("Level \(levelNumber)")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(AppColors.textPrimary)

                HStack(spacing: 2) {
                    Text("Score \(score)")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundColor(AppColors.scoreOrange)
                        .scaleEffect(scorePopScale)
                        .onChange(of: score) { _ in
                            scorePopScale = 1.25
                            withAnimation(.easeOut(duration: 0.3)) {
                                scorePopScale = 1.0
                            }
                        }
                    Text("✨")
                        .font(.system(size: 10))
                }
            }

            Spacer()

            HStack(spacing: 3) {
                ForEach(0..<maxLives, id: \.self) { index in
                    let isAlive = index < lives
                    FishBiscuitView(size: 16)
                        .scaleEffect(isAlive ? 1.0 : 0.85)
                        .opacity(isAlive ? 1.0 : 0.25)
                        .animation(.easeInOut(duration: 0.25), value: isAlive)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)

            Spacer()

            circleButton(systemName: "gearshape.fill", action: onSettings)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }

    private func circleButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(AppColors.textPrimary)
                .frame(width: 36, height: 36)
                .background(Color.white)
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.10), radius: 3, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
