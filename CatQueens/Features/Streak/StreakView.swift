import SwiftUI

struct StreakView: View {
    @ObservedObject var streakRepo: StreakRepository
    @ObservedObject var progressRepo: LocalProgressRepository
    let showToast: (String) -> Void
    let onBackToHome: () -> Void
    let onPlayLevel: (Int) -> Void
    let onOpenDaily: () -> Void

    var body: some View {
        let info = streakRepo.streakInfo
        let progress = progressRepo.progress
        let currentLevel = progress.highestLevelUnlocked > 0 ? progress.highestLevelUnlocked : progress.currentLevel
        let isDailyUnlocked = progress.highestLevelUnlocked > 25

        let now = Date()
        let todayStr = StreakRepository.formatDate(now)
        let hasPlayedToday = info.lastPlayedDate == todayStr
        // Calendar weekday: 1=Sun, 2=Mon .. 7=Sat -> convert to 0=Mon..6=Sun
        let calWeekday = Calendar.current.component(.weekday, from: now)
        let todayWeekdayIndex = (calWeekday + 5) % 7
        let dayLabels = ["M", "T", "W", "T", "F", "S", "S"]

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

                    Text("Daily Streak")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(AppColors.textBrown)

                    Spacer()

                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                VStack(spacing: 0) {
                    Spacer()

                    ZStack {
                        Circle()
                            .fill(Color(hex: 0xFFB74D, alpha: 0.25))
                            .frame(width: 100, height: 100)

                        Text("🪶")
                            .font(.system(size: 44))
                            .offset(x: -28, y: -18)

                        Text("🧶")
                            .font(.system(size: 78))
                    }
                    .frame(width: 140, height: 120)

                    Spacer().frame(height: 16)

                    Text("\(info.currentStreak)")
                        .font(.system(size: 64, weight: .black))
                        .foregroundColor(AppColors.accentOrange)

                    Spacer().frame(height: 6)

                    Text("Current Streak")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundColor(AppColors.accentOrange)

                    Spacer().frame(height: 10)

                    Text("Best Streak: \(info.bestStreak)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppColors.textMutedBrown)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color.white)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: 0xFFE0B2), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)

                    Spacer()
                    Spacer()

                    // 7-day row container
                    HStack {
                        ForEach(0..<7, id: \.self) { i in
                            let isPastOrToday = i <= todayWeekdayIndex
                            let isToday = i == todayWeekdayIndex
                            let daysAgo = todayWeekdayIndex - i
                            let isPlayed = isPastOrToday && (
                                hasPlayedToday
                                    ? daysAgo < info.currentStreak
                                    : (daysAgo > 0 && daysAgo <= info.currentStreak)
                            )
                            let isGiftDay = i == 6

                            VStack(spacing: 8) {
                                Text(dayLabels[i])
                                    .font(.system(size: 13, weight: isToday ? .black : .semibold))
                                    .foregroundColor(isToday ? AppColors.accentOrange : AppColors.textMutedBrown)

                                if isGiftDay && !isPlayed {
                                    Text("🎁")
                                        .font(.system(size: 20))
                                        .frame(width: 38, height: 38)
                                        .background(Color(hex: 0xFFF3E0))
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(isToday ? AppColors.accentOrange : Color.clear, lineWidth: 1.5)
                                        )
                                } else if isPlayed {
                                    Image(systemName: "pawprint.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.white)
                                        .frame(width: 38, height: 38)
                                        .background(AppColors.accentOrange)
                                        .clipShape(Circle())
                                        .shadow(color: AppColors.accentOrange.opacity(0.4), radius: 3, x: 0, y: 2)
                                } else {
                                    Image(systemName: "pawprint.fill")
                                        .font(.system(size: 17))
                                        .foregroundColor(
                                            isToday
                                                ? Color(hex: 0xFFB74D, alpha: 0.85)
                                                : Color(hex: 0xAFA398)
                                        )
                                        .frame(width: 38, height: 38)
                                        .background(isToday ? Color(hex: 0xF3ECE4) : Color(hex: 0xE8E1DA))
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(isToday ? AppColors.accentOrange : Color.clear, lineWidth: 1.5)
                                        )
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 18)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.05), radius: 7, x: 0, y: 4)

                    Spacer()
                    Spacer()
                    Spacer()

                    Button {
                        onPlayLevel(currentLevel)
                    } label: {
                        Text(hasPlayedToday ? "Continue Level \(currentLevel)" : "Play Level \(currentLevel)")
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

                    if isDailyUnlocked {
                        Button(action: onOpenDaily) {
                            HStack(spacing: 8) {
                                Image(systemName: "calendar")
                                    .foregroundColor(AppColors.accentOrange)
                                Text("Daily Challenge")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(AppColors.textBrown)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(Color(hex: 0xFFB74D), lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            showToast("🔒 Beat Level 25 to unlock Daily Challenge! (Current: Level \(currentLevel)/25)")
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(.gray)
                                Text("Daily Challenge (Unlocks at Level 25)")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(Color(hex: 0xE0E0E0), lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer().frame(height: 16)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }
        }
    }
}
