import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsRepo: SettingsRepository
    let onBackToHome: () -> Void

    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button(action: onBackToHome) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("Settings")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)

                    Spacer()

                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                ScrollView {
                    VStack(spacing: 12) {
                        switchCard(
                            label: "Background Music",
                            subtitle: "Relaxing ambient melodies",
                            systemName: "music.note",
                            isOn: Binding(
                                get: { settingsRepo.settings.musicEnabled },
                                set: {
                                    settingsRepo.setMusicEnabled($0)
                                    SoundService.shared.playClick()
                                }
                            )
                        )

                        switchCard(
                            label: "Sound Effects",
                            subtitle: "Tap, pop & victory sounds",
                            systemName: "speaker.wave.2.fill",
                            isOn: Binding(
                                get: { settingsRepo.settings.sfxEnabled },
                                set: {
                                    settingsRepo.setSfxEnabled($0)
                                    SoundService.shared.playClick()
                                }
                            )
                        )

                        switchCard(
                            label: "Cat Voices",
                            subtitle: "Cute meows when placing cats",
                            systemName: "pawprint.fill",
                            isOn: Binding(
                                get: { settingsRepo.settings.catVoiceEnabled },
                                set: {
                                    settingsRepo.setCatVoiceEnabled($0)
                                    SoundService.shared.playClick()
                                }
                            )
                        )

                        switchCard(
                            label: "Haptic Feedback",
                            subtitle: "Subtle vibrations on interaction",
                            systemName: "iphone.radiowaves.left.and.right",
                            isOn: Binding(
                                get: { settingsRepo.settings.hapticEnabled },
                                set: {
                                    settingsRepo.setHapticEnabled($0)
                                    SoundService.shared.playClick()
                                }
                            )
                        )

                        Divider()
                            .padding(.vertical, 8)

                        switchCard(
                            label: "Pattern Mode",
                            subtitle: "Colorblind friendly region patterns",
                            systemName: "square.grid.3x3.fill",
                            isOn: Binding(
                                get: { settingsRepo.settings.patternMode },
                                set: {
                                    settingsRepo.setPatternMode($0)
                                    SoundService.shared.playClick()
                                }
                            )
                        )

                        Text("CatQueens v1.0.0 • Cozy Puzzle")
                            .font(.system(size: 13))
                            .foregroundColor(Color(hex: 0x9E9E9E))
                            .padding(.top, 20)
                    }
                    .padding(20)
                }
            }
        }
    }

    private func switchCard(
        label: String,
        subtitle: String,
        systemName: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: systemName)
                .font(.system(size: 20))
                .foregroundColor(AppColors.primary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(AppColors.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}
