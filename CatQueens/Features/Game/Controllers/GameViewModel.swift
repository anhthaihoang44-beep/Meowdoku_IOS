import Combine
import Foundation

final class GameViewModel: ObservableObject {
    @Published private(set) var state: GameState

    private let progressRepo: ProgressRepositoryProtocol
    private let streakRepo: StreakRepository?
    private let enableTimer: Bool
    private var timer: Timer?
    private var errorClearWorkItem: DispatchWorkItem?

    init(
        initialLevel: LevelConfig,
        progressRepo: ProgressRepositoryProtocol,
        streakRepo: StreakRepository? = nil,
        enableTimer: Bool = true
    ) {
        self.progressRepo = progressRepo
        self.streakRepo = streakRepo
        self.enableTimer = enableTimer
        self.state = Self.createInitialState(level: initialLevel)

        initFromStorage()
        if enableTimer {
            startTimer()
        }
    }

    deinit {
        timer?.invalidate()
        errorClearWorkItem?.cancel()
    }

    private static func createInitialState(level: LevelConfig) -> GameState {
        var marks: [CellPos: CellMark] = [:]
        for given in level.givens {
            marks[given] = .queen
        }
        return GameState(
            level: level,
            marks: marks,
            lives: 3,
            maxLives: 3,
            score: 0,
            elapsedSeconds: 0,
            status: .playing
        )
    }

    private func initFromStorage() {
        let progress = progressRepo.loadProgress()
        state.autoPlaceRemaining = progress.autoPlaceBoosters
        state.hintsRemaining = progress.hintBoosters
        state.autoXAfterQueen = progress.autoXAfterQueen
    }

    private func startTimer() {
        timer?.invalidate()
        guard enableTimer else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.state.status == .playing {
                self.state.elapsedSeconds += 1
            }
        }
    }

    func loadLevel(_ levelNumber: Int) {
        let level = LevelGenerator.generateLevel(levelNumber: levelNumber)
        var next = Self.createInitialState(level: level)
        next.autoPlaceRemaining = state.autoPlaceRemaining
        next.hintsRemaining = state.hintsRemaining
        next.autoXAfterQueen = state.autoXAfterQueen
        state = next
        startTimer()
    }

    func restartLevel() {
        loadLevel(state.level.levelNumber)
    }

    func tapCell(_ pos: CellPos) {
        guard state.status == .playing else { return }
        guard !state.isGiven(pos) else { return }

        let currentMark = state.getMarkAt(pos)
        if currentMark.isX || currentMark == .queen {
            state.marks.removeValue(forKey: pos)
        } else {
            state.marks[pos] = .xMark
        }
        state.lastErrorCell = nil
        state.highlightedCell = nil
        state.hintExplanation = nil
    }

    func doubleTapCell(_ pos: CellPos) {
        guard state.status == .playing else { return }
        guard !state.isGiven(pos) else { return }

        if state.getMarkAt(pos) == .queen {
            state.marks.removeValue(forKey: pos)
            return
        }

        if state.level.solution.contains(pos) {
            applyCorrectQueen(pos)
        } else {
            applyIncorrectQueen(pos)
        }
    }

    func dragMarkX(_ pos: CellPos) {
        guard state.status == .playing else { return }
        guard !state.isGiven(pos) else { return }
        guard state.getMarkAt(pos) == .empty else { return }
        state.marks[pos] = .xMark
    }

    private func applyCorrectQueen(_ pos: CellPos) {
        var newMarks = state.marks
        newMarks[pos] = .queen

        if state.autoXAfterQueen {
            autoFillX(&newMarks, queenPos: pos, level: state.level)
        }

        let won = state.level.solution.allSatisfy { newMarks[$0] == .queen }
        var newScore = state.score + 100

        if won {
            SoundService.shared.playWin()
            for r in 0..<state.level.n {
                for c in 0..<state.level.n {
                    let p = CellPos(row: r, col: c)
                    if newMarks[p] != .queen {
                        newMarks[p] = .autoXMark
                    }
                }
            }

            timer?.invalidate()
            let breakdown = ScoreCalculator.calculate(
                n: state.level.n,
                elapsedSeconds: state.elapsedSeconds,
                livesLeft: state.lives,
                hintsUsed: state.hintsUsedCount
            )
            newScore = breakdown.totalScore

            progressRepo.recordLevelVictory(
                levelNumber: state.level.levelNumber,
                score: newScore,
                timeSeconds: state.elapsedSeconds
            )
            streakRepo?.recordDayPlayed(today: Date())
        } else {
            SoundService.shared.playQueen()
            SoundService.shared.playMeow()
        }

        state.marks = newMarks
        state.score = newScore
        state.lastSuccessCell = pos
        state.lastErrorCell = nil
        state.status = won ? .won : .playing
    }

    private func applyIncorrectQueen(_ pos: CellPos) {
        SoundService.shared.playError()
        SoundService.shared.heavyHaptic()

        let newLives = state.lives - 1
        let isLost = newLives <= 0
        if isLost {
            timer?.invalidate()
        }

        state.lives = newLives
        state.lastErrorCell = pos
        state.errorKey += 1
        state.status = isLost ? .lost : .playing

        errorClearWorkItem?.cancel()
        if !isLost && enableTimer {
            let item = DispatchWorkItem { [weak self] in
                guard let self = self else { return }
                if self.state.lastErrorCell == pos {
                    self.state.lastErrorCell = nil
                }
            }
            errorClearWorkItem = item
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9, execute: item)
        }
    }

    private func autoFillX(_ marksMap: inout [CellPos: CellMark], queenPos: CellPos, level: LevelConfig) {
        let n = level.n
        let qRegion = level.getRegionAt(queenPos)

        for r in 0..<n {
            for c in 0..<n {
                let p = CellPos(row: r, col: c)
                if p == queenPos { continue }
                if marksMap[p] == .queen { continue }

                if r == queenPos.row ||
                    c == queenPos.col ||
                    level.getRegionAt(p) == qRegion ||
                    queenPos.isAdjacent8(p) {
                    marksMap[p] = .autoXMark
                }
            }
        }
    }

    @discardableResult
    func useAutoPlace() -> Bool {
        guard state.status == .playing else { return false }
        guard state.autoPlaceRemaining > 0 else { return false }

        guard let targetQueen = state.level.solution.first(where: { state.getMarkAt($0) != .queen }) else {
            return false
        }

        state.autoPlaceRemaining -= 1
        progressRepo.consumeBooster(autoPlace: true, hint: false, undo: false)
        applyCorrectQueen(targetQueen)
        return true
    }

    @discardableResult
    func useHint() -> Bool {
        guard state.status == .playing else { return false }
        guard state.hintsRemaining > 0 else { return false }

        guard let targetQueen = state.level.solution.first(where: { state.getMarkAt($0) != .queen }) else {
            return false
        }

        let reg = state.level.getRegionAt(targetQueen)
        let explanation = "Hint: Color region \(reg + 1) needs 1 cat at row \(targetQueen.row + 1), col \(targetQueen.col + 1)!"

        state.hintsRemaining -= 1
        state.hintsUsedCount += 1
        state.highlightedCell = targetQueen
        state.hintExplanation = explanation
        progressRepo.consumeBooster(autoPlace: false, hint: true, undo: false)
        return true
    }

    func toggleAutoX(_ enabled: Bool) {
        state.autoXAfterQueen = enabled
        progressRepo.setAutoX(enabled)
    }
}
