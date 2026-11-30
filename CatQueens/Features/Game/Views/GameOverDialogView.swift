import SwiftUI

struct GameOverDialogView: View {
    let levelNumber: Int
    let onRetry: () -> Void
    var onHome: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("😿")
                    .font(.system(size: 48))
                    .padding(.bottom, 8)

                Text("Out of Lives!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.bottom, 4)

                Text("Don't give up! You can retry and solve this puzzle.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 24)

                Button(action: onRetry) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 18, weight: .bold))
                        Text("Try Again")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(AppColors.primary)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.12), radius: 3, x: 0, y: 2)
                }
                .buttonStyle(.plain)

                if let onHome = onHome {
                    Button(action: onHome) {
                        Text("Back to Home")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(AppColors.textPrimary, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 10)
                }
            }
            .padding(24)
            .background(AppColors.background)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.15), radius: 14, x: 0, y: 8)
            .padding(.horizontal, 24)
        }
    }
}
