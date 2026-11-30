import SwiftUI

private let avatarEmojis = ["🐱", "😸", "😹", "😻", "😼", "😽", "🙀", "🦁"]
private let frameEmojis = ["👑", "⭐", "🌸", "🎀", "💎"]
private let skinEmojis = ["🐈", "🐈‍⬛", "🐅", "🐆", "🦊", "🐾"]

struct ProfileView: View {
    @ObservedObject var profileRepo: ProfileRepository
    let showToast: (String) -> Void
    let onBackToHome: () -> Void

    @State private var selectedTab = 0

    var body: some View {
        let profile = profileRepo.profile

        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBackToHome) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("Profile")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)

                    Spacer()

                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                Spacer().frame(height: 12)

                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 92, height: 92)
                        .overlay(
                            Text(avatarEmojis[profile.avatarIndex % avatarEmojis.count])
                                .font(.system(size: 44))
                        )

                    Image(systemName: "star.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(6)
                        .background(AppColors.primary)
                        .clipShape(Circle())
                }

                Spacer().frame(height: 10)

                Text("ID: \(profile.id)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)

                Spacer().frame(height: 16)

                // Tabs
                HStack(spacing: 0) {
                    tabButton(title: "Avatar", index: 0)
                    tabButton(title: "Frame", index: 1)
                    tabButton(title: "Cat Skin", index: 2)
                }

                Divider()

                // Grid Content
                ScrollView {
                    if selectedTab == 0 {
                        selectionGrid(
                            itemCount: 8,
                            selectedIndex: profile.avatarIndex,
                            emojis: avatarEmojis
                        ) { profileRepo.updateAvatar($0) }
                    } else if selectedTab == 1 {
                        selectionGrid(
                            itemCount: 5,
                            selectedIndex: profile.frameIndex,
                            emojis: frameEmojis
                        ) { profileRepo.updateFrame($0) }
                    } else {
                        selectionGrid(
                            itemCount: 6,
                            selectedIndex: profile.catSkinIndex,
                            emojis: skinEmojis
                        ) { profileRepo.updateCatSkin($0) }
                    }
                }
                .frame(maxHeight: .infinity)

                Button {
                    showToast("Profile settings saved!")
                    onBackToHome()
                } label: {
                    Text("Confirm")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(AppColors.primary)
                        .cornerRadius(16)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }
        }
    }

    private func tabButton(title: String, index: Int) -> some View {
        let isSelected = selectedTab == index
        return Button {
            selectedTab = index
        } label: {
            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? AppColors.primary : AppColors.textSecondary)
                Rectangle()
                    .fill(isSelected ? AppColors.primary : Color.clear)
                    .frame(height: 2.5)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
        }
        .buttonStyle(.plain)
    }

    private func selectionGrid(
        itemCount: Int,
        selectedIndex: Int,
        emojis: [String],
        onSelect: @escaping (Int) -> Void
    ) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<itemCount, id: \.self) { index in
                let isSelected = index == selectedIndex
                Button {
                    onSelect(index)
                } label: {
                    ZStack(alignment: .bottomTrailing) {
                        Circle()
                            .fill(Color.white)
                            .aspectRatio(1, contentMode: .fit)
                            .overlay(
                                Text(emojis[index % emojis.count])
                                    .font(.system(size: 28))
                            )
                            .overlay(
                                Circle()
                                    .stroke(
                                        isSelected ? AppColors.primary : Color(hex: 0xE0E0E0),
                                        lineWidth: isSelected ? 3 : 1.5
                                    )
                            )
                            .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 2)

                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Color(hex: 0x4CAF50))
                                .background(Color.white.clipShape(Circle()))
                                .offset(x: 2, y: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
    }
}
