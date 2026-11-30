import SwiftUI

struct BoosterRowView: View {
    let autoPlaceCount: Int
    let hintCount: Int
    let onAutoPlace: () -> Void
    let onHint: () -> Void
    let onUndoLocked: () -> Void

    var body: some View {
        HStack {
            Spacer()
            boosterButton(
                badgeCount: autoPlaceCount,
                label: "Auto Place",
                action: {
                    SoundService.shared.playClick()
                    onAutoPlace()
                }
            ) {
                CatFaceView(size: 28)
            }

            Spacer()

            boosterButton(
                badgeCount: hintCount,
                label: "Hint",
                action: {
                    SoundService.shared.playClick()
                    onHint()
                }
            ) {
                Text("💡")
                    .font(.system(size: 26))
            }

            Spacer()

            lockedButton(
                lockText: "Lv.21",
                label: "Undo",
                action: {
                    SoundService.shared.playError()
                    onUndoLocked()
                }
            )
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
    }

    private func boosterButton<Content: View>(
        badgeCount: Int,
        label: String,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 4) {
            Button(action: action) {
                ZStack(alignment: .topTrailing) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 58, height: 58)
                            .shadow(color: Color.black.opacity(0.12), radius: 3, x: 0, y: 2)
                        content()
                    }

                    Text("\(badgeCount)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppColors.primary)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white, lineWidth: 1.5)
                        )
                        .offset(x: 4, y: -4)
                }
            }
            .buttonStyle(.plain)

            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(AppColors.textPrimary)
        }
    }

    private func lockedButton(
        lockText: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 4) {
            Button(action: action) {
                VStack(spacing: 2) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    Text(lockText)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                }
                .frame(width: 58, height: 58)
                .background(Color(hex: 0xEEEEEE))
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.06), radius: 1, x: 0, y: 1)
            }
            .buttonStyle(.plain)

            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.gray)
        }
    }
}
