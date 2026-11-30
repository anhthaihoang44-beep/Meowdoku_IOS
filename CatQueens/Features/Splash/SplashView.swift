import SwiftUI

struct SplashView: View {
    let onFinished: () -> Void

    private static let quotes = [
        "You will win!",
        "Patience brings victory.",
        "Cats always lead the way.",
        "Keep trying, success will come.",
        "Every move is a discovery.",
    ]

    @State private var quote: String = Self.quotes.randomElement() ?? "You will win!"

    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                Text(quote)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, alignment: .center)

                Spacer().frame(height: 12)

                HStack {
                    Spacer()
                    Text("- CatQueens")
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 24)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(AppColors.progressBg)
                            .frame(height: 8)
                        Rectangle()
                            .fill(AppColors.progressFill)
                            .frame(width: geo.size.width * 0.6, height: 8)
                    }
                }
                .frame(height: 8)

                Spacer().frame(height: 8)

                Image(systemName: "pawprint.fill")
                    .font(.system(size: 42))
                    .foregroundColor(AppColors.catHead)
                    .frame(width: 48, height: 48)

                Spacer().frame(height: 24)

                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 76))
                    .foregroundColor(AppColors.logo)
                    .frame(width: 96, height: 96)

                Spacer().frame(height: 48)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                onFinished()
            }
        }
    }
}
