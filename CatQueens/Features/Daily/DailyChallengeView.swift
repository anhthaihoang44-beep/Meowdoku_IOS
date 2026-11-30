import SwiftUI

struct DailyChallengeView: View {
    @ObservedObject var progressRepo: LocalProgressRepository
    let dailyRepo: DailyChallengeRepository
    let onBackToHome: () -> Void
    let onStartLevel: (Int) -> Void

    @State private var challenge: DailyChallenge? = nil

    var body: some View {
        let progress = progressRepo.progress
        let currentLevel = progress.highestLevelUnlocked > 0 ? progress.highestLevelUnlocked : progress.currentLevel
        let isUnlocked = progress.highestLevelUnlocked > 25

        ZStack {
            AppColors.warmCream
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(action: onBackToHome) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(AppColors.textBrown)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("Daily Challenge")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(AppColors.textBrown)

                    Spacer()

                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                if !isUnlocked {
                    lockedView(currentLevel: currentLevel)
                } else if let ch = challenge {
                    unlockedView(challenge: ch)
                } else {
                    Spacer()
                    ProgressView()
                        .tint(AppColors.primary)
                    Spacer()
                }
            }
        }
        .onAppear {
            if isUnlocked {
                challenge = dailyRepo.loadTodayChallenge()
            }
        }
    }

    private func lockedView(currentLevel: Int) -> some View {
        let progressVal = min(1.0, max(0.0, Double(currentLevel) / 25.0))

        return VStack(spacing: 0) {
            Spacer()

            Circle()
                .fill(Color(hex: 0xFFECB3, alpha: 0.5))
                .frame(width: 110, height: 110)
                .overlay(
                    Text("🔒")
                        .font(.system(size: 54))
                )

            Spacer().frame(height: 24)

            Text("Unlocks After Level 25")
                .font(.system(size: 24, weight: .black))
                .foregroundColor(AppColors.textDarkBrown)

            Spacer().frame(height: 10)

            Text("You need to beat Level 25 in the main mode to unlock Daily Challenge!")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(AppColors.textMutedBrown)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer().frame(height: 32)

            VStack(spacing: 12) {
                HStack {
                    Text("Unlock Progress")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppColors.textBrown)
                    Spacer()
                    Text("Level \(currentLevel) / 25")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(AppColors.accentOrange)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(hex: 0xEFEBE9))
                            .frame(height: 10)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(AppColors.accentOrange)
                            .frame(width: geo.size.width * progressVal, height: 10)
                    }
                }
                .frame(height: 10)
            }
            .padding(18)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 3)

            Spacer()

            Button {
                onStartLevel(currentLevel)
            } label: {
                Text("Continue Level \(currentLevel)")
                    .font(.system(size: 18, weight: .black))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(AppColors.accentOrange)
                    .cornerRadius(20)
                    .shadow(color: AppColors.accentOrange.opacity(0.4), radius: 4, x: 0, y: 3)
            }
            .buttonStyle(.plain)

            Spacer().frame(height: 12)

            Button(action: onBackToHome) {
                Text("Back to Home")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textMutedBrown)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 24)
    }

    private func unlockedView(challenge: DailyChallenge) -> some View {
        let bestTimeText: String = {
            if let sec = challenge.bestTimeSeconds {
                return String(format: "%d:%02d", sec / 60, sec % 60)
            }
            return "None yet"
        }()

        return VStack(spacing: 0) {
            Spacer()

            Text("🗓️")
                .font(.system(size: 64))
            Spacer().frame(height: 16)
            Text("Today's Challenge")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(AppColors.textPrimary)
            Spacer().frame(height: 8)
            Text("Special daily puzzle. Sharpen your mind every day!")
                .font(.system(size: 14))
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
            Spacer().frame(height: 32)

            VStack(spacing: 12) {
                HStack {
                    Text("Level:")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text("Level \(challenge.levelNumber)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppColors.primary)
                }
                Divider()
                HStack {
                    Text("Best Record:")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text(bestTimeText)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppColors.primary)
                }
            }
            .padding(20)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 7, x: 0, y: 5)

            Spacer()

            Button {
                onStartLevel(challenge.levelNumber)
            } label: {
                Text("Start Challenge")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(AppColors.primary)
                    .cornerRadius(18)
                    .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 2)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
    }
}
