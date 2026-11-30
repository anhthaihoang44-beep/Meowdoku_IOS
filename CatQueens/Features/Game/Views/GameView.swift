import SwiftUI

struct GameView: View {
    @ObservedObject var progressRepo: LocalProgressRepository
    @ObservedObject var streakRepo: StreakRepository
    @ObservedObject var settingsRepo: SettingsRepository
    let initialLevel: Int
    let showToast: (String) -> Void
    let onBackToHome: () -> Void

    @StateObject private var viewModel: GameViewModel
    @State private var currentLevel: Int
    @State private var showQuickSettings = false

    init(
        initialLevel: Int,
        progressRepo: LocalProgressRepository,
        streakRepo: StreakRepository,
        settingsRepo: SettingsRepository,
        showToast: @escaping (String) -> Void,
        onBackToHome: @escaping () -> Void
    ) {
        self.initialLevel = initialLevel
        self.progressRepo = progressRepo
        self.streakRepo = streakRepo
        self.settingsRepo = settingsRepo
        self.showToast = showToast
        self.onBackToHome = onBackToHome
        let levelConfig = LevelGenerator.generateLevel(levelNumber: initialLevel)
        _currentLevel = State(initialValue: initialLevel)
        _viewModel = StateObject(
            wrappedValue: GameViewModel(
                initialLevel: levelConfig,
                progressRepo: progressRepo,
                streakRepo: streakRepo
            )
        )
    }

    var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                GameHeaderView(
                    levelNumber: currentLevel,
                    score: viewModel.state.score,
                    lives: viewModel.state.lives,
                    maxLives: viewModel.state.maxLives,
                    onBack: onBackToHome,
                    onSettings: {
                        withAnimation(.easeOut(duration: 0.25)) {
                            showQuickSettings = true
                        }
                    }
                )

                RuleCardsView()

                CatProgressBarView(
                    n: viewModel.state.level.n,
                    completedRegions: viewModel.state.completedRegions,
                    regionColors: AppColors.regionColors
                )

                if let explanation = viewModel.state.hintExplanation {
                    HStack(spacing: 8) {
                        Text("💡")
                            .font(.system(size: 18))
                        Text(explanation)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(AppColors.scoreOrange)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color(hex: 0xFFF3E0))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: 0xFFB74D), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                }

                BoardView(
                    state: viewModel.state,
                    regionColors: AppColors.regionColors,
                    showPattern: settingsRepo.settings.patternMode,
                    onTapCell: { pos in viewModel.tapCell(pos) },
                    onDoubleTapCell: { pos in viewModel.doubleTapCell(pos) },
                    onDragCell: { pos in viewModel.dragMarkX(pos) }
                )
                .frame(maxHeight: .infinity)

                BoosterRowView(
                    autoPlaceCount: viewModel.state.autoPlaceRemaining,
                    hintCount: viewModel.state.hintsRemaining,
                    onAutoPlace: {
                        let success = viewModel.useAutoPlace()
                        if !success && viewModel.state.autoPlaceRemaining <= 0 {
                            showToast("No Auto Place boosters remaining!")
                        }
                    },
                    onHint: {
                        let success = viewModel.useHint()
                        if !success && viewModel.state.hintsRemaining <= 0 {
                            showToast("No Hint boosters remaining!")
                        }
                    },
                    onUndoLocked: {
                        showToast("Undo booster unlocks at Level 21")
                    }
                )
            }

            if viewModel.state.status == .won {
                WinDialogView(
                    levelNumber: currentLevel,
                    score: viewModel.state.score,
                    elapsedSeconds: viewModel.state.elapsedSeconds,
                    onNextLevel: {
                        currentLevel += 1
                        viewModel.loadLevel(currentLevel)
                    },
                    onReplay: {
                        viewModel.restartLevel()
                    }
                )
            } else if viewModel.state.status == .lost {
                GameOverDialogView(
                    levelNumber: currentLevel,
                    onRetry: { viewModel.restartLevel() },
                    onHome: onBackToHome
                )
            }

            if showQuickSettings {
                quickSettingsSheet
            }
        }
    }

    private var quickSettingsSheet: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showQuickSettings = false
                    }
                }

            VStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 4)

                Text("Game Settings")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)

                Toggle(isOn: Binding(
                    get: { viewModel.state.autoXAfterQueen },
                    set: { viewModel.toggleAutoX($0) }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Auto-fill X")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        Text("Automatically cross out invalid cells when placing a cat")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .tint(AppColors.primary)

                Toggle(isOn: Binding(
                    get: { settingsRepo.settings.patternMode },
                    set: { settingsRepo.setPatternMode($0) }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pattern Mode")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        Text("Colorblind friendly region patterns on board")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .tint(AppColors.primary)

                Button {
                    showQuickSettings = false
                    viewModel.restartLevel()
                } label: {
                    Text("Replay This Level")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppColors.textPrimary, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(24)
            .background(
                AppColors.background
                    .cornerRadius(28)
            )
            .transition(.move(edge: .bottom))
        }
    }
}
