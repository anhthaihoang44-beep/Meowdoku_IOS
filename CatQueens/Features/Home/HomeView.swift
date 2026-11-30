import SwiftUI

struct HomeView: View {
    @ObservedObject var progressRepo: LocalProgressRepository
    @ObservedObject var streakRepo: StreakRepository
    let showToast: (String) -> Void
    let onOpenProfile: () -> Void
    let onOpenStreak: () -> Void
    let onOpenSettings: () -> Void
    let onPlayLevel: (Int) -> Void
    let onOpenDaily: () -> Void

    var body: some View {
        let progress = progressRepo.progress
        let currentLevel = progress.highestLevelUnlocked > 0 ? progress.highestLevelUnlocked : progress.currentLevel
        let isDailyUnlocked = progress.highestLevelUnlocked > 25

        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                HStack {
                    Button {
                        SoundService.shared.playClick()
                        onOpenProfile()
                    } label: {
                        Image(systemName: "person.fill")
                            .font(.system(size: 22))
                            .foregroundColor(AppColors.primary)
                            .padding(10)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        SoundService.shared.playClick()
                        onOpenStreak()
                    } label: {
                        HStack(spacing: 6) {
                            Text("🧶")
                                .font(.system(size: 16))
                            Text("\(streakRepo.streakInfo.currentStreak)")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(AppColors.primary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        SoundService.shared.playClick()
                        onOpenSettings()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 22))
                            .foregroundColor(AppColors.textPrimary)
                            .padding(10)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }

                Spacer()
                Spacer()

                // Title & Logo
                Text("👑")
                    .font(.system(size: 48))
                Spacer().frame(height: 8)
                Text("CatQueens")
                    .font(.system(size: 38, weight: .black))
                    .tracking(1.2)
                    .foregroundColor(AppColors.textPrimary)
                Spacer().frame(height: 6)
                Text("Cozy Cat Puzzle")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppColors.textSecondary)
                Spacer().frame(height: 24)
                Text("🐱")
                    .font(.system(size: 90))

                Spacer()
                Spacer()
                Spacer()

                // Primary Play Button
                Button {
                    SoundService.shared.playClick()
                    onPlayLevel(currentLevel)
                } label: {
                    Text("Level \(currentLevel)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AppColors.primary)
                        .cornerRadius(18)
                        .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(.plain)

                Spacer().frame(height: 14)

                // Daily Challenge Button
                if isDailyUnlocked {
                    Button {
                        SoundService.shared.playClick()
                        onOpenDaily()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .foregroundColor(AppColors.primary)
                            Text("Daily Challenge")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .cornerRadius(18)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color(hex: 0xE0E0E0), lineWidth: 1.5)
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        SoundService.shared.playError()
                        showToast("🔒 Beat Level 25 to unlock Daily Challenge! (Current: Level \(currentLevel)/25)")
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                            Text("Daily Challenge")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color(hex: 0xEBE5DF))
                        .cornerRadius(18)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color(hex: 0xE0E0E0), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                }

                Spacer().frame(height: 24)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
    }
}
