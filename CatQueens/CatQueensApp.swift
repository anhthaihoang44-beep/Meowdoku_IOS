import SwiftUI
import UIKit

enum AppRoute: Equatable {
    case splash
    case home
    case game(Int)
    case profile
    case streak
    case daily
    case settings
}

final class OrientationAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .portrait
    }
}

@main
struct CatQueensApp: App {
    @UIApplicationDelegateAdaptor(OrientationAppDelegate.self) var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var progressRepo = LocalProgressRepository()
    @StateObject private var profileRepo = ProfileRepository()
    @StateObject private var streakRepo = StreakRepository()
    @StateObject private var settingsRepo = SettingsRepository()
    private let dailyRepo = DailyChallengeRepository()

    @State private var route: AppRoute = .splash
    @State private var toastMessage: String? = nil
    @State private var toastDismissTask: DispatchWorkItem? = nil

    var body: some Scene {
        WindowGroup {
            ZStack(alignment: .bottom) {
                Group {
                    switch route {
                    case .splash:
                        SplashView(onFinished: { route = .home })
                    case .home:
                        HomeView(
                            progressRepo: progressRepo,
                            streakRepo: streakRepo,
                            showToast: showToast,
                            onOpenProfile: { route = .profile },
                            onOpenStreak: { route = .streak },
                            onOpenSettings: { route = .settings },
                            onPlayLevel: { level in route = .game(level) },
                            onOpenDaily: { route = .daily }
                        )
                    case .game(let level):
                        GameView(
                            initialLevel: level,
                            progressRepo: progressRepo,
                            streakRepo: streakRepo,
                            settingsRepo: settingsRepo,
                            showToast: showToast,
                            onBackToHome: { route = .home }
                        )
                    case .profile:
                        ProfileView(
                            profileRepo: profileRepo,
                            showToast: showToast,
                            onBackToHome: { route = .home }
                        )
                    case .streak:
                        StreakView(
                            streakRepo: streakRepo,
                            progressRepo: progressRepo,
                            showToast: showToast,
                            onBackToHome: { route = .home },
                            onPlayLevel: { level in route = .game(level) },
                            onOpenDaily: { route = .daily }
                        )
                    case .daily:
                        DailyChallengeView(
                            progressRepo: progressRepo,
                            dailyRepo: dailyRepo,
                            onBackToHome: { route = .home },
                            onStartLevel: { level in route = .game(level) }
                        )
                    case .settings:
                        SettingsView(
                            settingsRepo: settingsRepo,
                            onBackToHome: { route = .home }
                        )
                    }
                }

                if let msg = toastMessage {
                    Text(msg)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColors.textDarkBrown)
                        .cornerRadius(14)
                        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                        .transition(.opacity)
                }
            }
            .onAppear {
                SoundService.shared.initialize()
                SoundService.shared.startBgm()
            }
            .onChange(of: scenePhase) { phase in
                switch phase {
                case .active:
                    if SoundService.shared.isMusicEnabled {
                        SoundService.shared.startBgm()
                    }
                case .background, .inactive:
                    SoundService.shared.pauseBgm()
                @unknown default:
                    break
                }
            }
        }
    }

    private func showToast(_ message: String) {
        toastDismissTask?.cancel()
        withAnimation(.easeInOut(duration: 0.2)) {
            toastMessage = message
        }
        let task = DispatchWorkItem {
            withAnimation(.easeInOut(duration: 0.2)) {
                toastMessage = nil
            }
        }
        toastDismissTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: task)
    }
}
