import Combine
import Foundation

protocol ProgressRepositoryProtocol {
    func loadProgress() -> GameProgress
    func saveProgress(_ progress: GameProgress)
    func recordLevelVictory(levelNumber: Int, score: Int, timeSeconds: Int)
    func consumeBooster(autoPlace: Bool, hint: Bool, undo: Bool)
    func addBoosters(autoPlace: Int, hint: Int, undo: Int)
    func setAutoX(_ enabled: Bool)
}

final class LocalProgressRepository: ObservableObject, ProgressRepositoryProtocol {
    private static let boxName = "catqueens_progress"
    private static let key = "progress_data"

    private let storage: StorageService
    @Published private(set) var progress: GameProgress

    init(storage: StorageService = UserDefaultsStorageService()) {
        self.storage = storage
        if let data = storage.getData(box: Self.boxName, key: Self.key),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = GameProgress()
        }
    }

    func loadProgress() -> GameProgress {
        progress
    }

    func saveProgress(_ progress: GameProgress) {
        self.progress = progress
        if let data = try? JSONEncoder().encode(progress) {
            storage.setData(box: Self.boxName, key: Self.key, data: data)
        }
    }

    func recordLevelVictory(levelNumber: Int, score: Int, timeSeconds: Int) {
        var current = loadProgress()
        let nextLevel = levelNumber + 1
        let highest = max(nextLevel, current.highestLevelUnlocked)

        let prevScore = current.levelHighScores[levelNumber] ?? 0
        if score > prevScore {
            current.levelHighScores[levelNumber] = score
        }

        let prevTime = current.levelBestTimesSeconds[levelNumber] ?? 999_999
        if timeSeconds < prevTime {
            current.levelBestTimesSeconds[levelNumber] = timeSeconds
        }

        if highest >= 21 && current.undoBoosters == 0 {
            current.undoBoosters = 3
        }

        current.currentLevel = highest
        current.highestLevelUnlocked = highest
        current.totalScore += score
        saveProgress(current)
    }

    func consumeBooster(autoPlace: Bool = false, hint: Bool = false, undo: Bool = false) {
        var current = loadProgress()
        if autoPlace {
            current.autoPlaceBoosters = max(0, min(999, current.autoPlaceBoosters - 1))
        }
        if hint {
            current.hintBoosters = max(0, min(999, current.hintBoosters - 1))
        }
        if undo {
            current.undoBoosters = max(0, min(999, current.undoBoosters - 1))
        }
        saveProgress(current)
    }

    func addBoosters(autoPlace: Int = 0, hint: Int = 0, undo: Int = 0) {
        var current = loadProgress()
        current.autoPlaceBoosters += autoPlace
        current.hintBoosters += hint
        current.undoBoosters += undo
        saveProgress(current)
    }

    func setAutoX(_ enabled: Bool) {
        var current = loadProgress()
        current.autoXAfterQueen = enabled
        saveProgress(current)
    }
}

final class ProfileRepository: ObservableObject {
    private static let boxName = "profile_box"
    private static let key = "profile"

    private let storage: StorageService
    @Published private(set) var profile: UserProfile

    init(storage: StorageService = UserDefaultsStorageService()) {
        self.storage = storage
        if let data = storage.getData(box: Self.boxName, key: Self.key),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.profile = decoded
        } else {
            let chars = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
            let id = String((0..<6).map { _ in chars.randomElement()! })
            let initial = UserProfile(id: id)
            self.profile = initial
            if let encoded = try? JSONEncoder().encode(initial) {
                storage.setData(box: Self.boxName, key: Self.key, data: encoded)
            }
        }
    }

    func saveProfile(_ profile: UserProfile) {
        self.profile = profile
        if let data = try? JSONEncoder().encode(profile) {
            storage.setData(box: Self.boxName, key: Self.key, data: data)
        }
    }

    func updateAvatar(_ index: Int) {
        var updated = profile
        updated.avatarIndex = index
        saveProfile(updated)
    }

    func updateFrame(_ index: Int) {
        var updated = profile
        updated.frameIndex = index
        saveProfile(updated)
    }

    func updateCatSkin(_ index: Int) {
        var updated = profile
        updated.catSkinIndex = index
        saveProfile(updated)
    }
}

final class StreakRepository: ObservableObject {
    private static let boxName = "streak_box"
    private static let key = "streak"

    private let storage: StorageService
    @Published private(set) var streakInfo: StreakInfo

    init(storage: StorageService = UserDefaultsStorageService()) {
        self.storage = storage
        if let data = storage.getData(box: Self.boxName, key: Self.key),
           let decoded = try? JSONDecoder().decode(StreakInfo.self, from: data) {
            self.streakInfo = decoded
        } else {
            let initial = StreakInfo()
            self.streakInfo = initial
            if let encoded = try? JSONEncoder().encode(initial) {
                storage.setData(box: Self.boxName, key: Self.key, data: encoded)
            }
        }
    }

    func saveStreak(_ info: StreakInfo) {
        self.streakInfo = info
        if let data = try? JSONEncoder().encode(info) {
            storage.setData(box: Self.boxName, key: Self.key, data: data)
        }
    }

    func recordDayPlayed(today: Date = Date()) {
        var info = streakInfo
        let todayStr = Self.formatDate(today)
        if info.lastPlayedDate == todayStr { return }

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
        if info.lastPlayedDate == Self.formatDate(yesterday) {
            info.currentStreak += 1
        } else {
            info.currentStreak = 1
        }
        if info.currentStreak > info.bestStreak {
            info.bestStreak = info.currentStreak
        }
        info.lastPlayedDate = todayStr
        saveStreak(info)
    }

    func resetStreakIfMissed(today: Date = Date()) {
        var info = streakInfo
        let todayStr = Self.formatDate(today)
        if info.lastPlayedDate == todayStr { return }

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
        if info.lastPlayedDate != Self.formatDate(yesterday) {
            info.currentStreak = 0
            saveStreak(info)
        }
    }

    static func formatDate(_ date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 2026, comps.month ?? 1, comps.day ?? 1)
    }
}

final class DailyChallengeRepository {
    private static let boxName = "daily_challenge_box"
    private let storage: StorageService

    init(storage: StorageService = UserDefaultsStorageService()) {
        self.storage = storage
    }

    func loadTodayChallenge(today: Date = Date()) -> DailyChallenge {
        let key = todayKey(today)
        if let data = storage.getData(box: Self.boxName, key: key),
           let decoded = try? JSONDecoder().decode(DailyChallenge.self, from: data) {
            return decoded
        }

        let comps = Calendar.current.dateComponents([.month, .day], from: today)
        let month = comps.month ?? 1
        let day = comps.day ?? 1
        let dayCode = Int("\(month)\(day)") ?? 1
        let levelNumber = (dayCode % 70) + 1
        let formatter = ISO8601DateFormatter()
        let challenge = DailyChallenge(levelNumber: levelNumber, seed: formatter.string(from: today))
        if let encoded = try? JSONEncoder().encode(challenge) {
            storage.setData(box: Self.boxName, key: key, data: encoded)
        }
        return challenge
    }

    func recordBestTime(seconds: Int, today: Date = Date()) {
        let key = todayKey(today)
        var challenge = loadTodayChallenge(today: today)
        if challenge.bestTimeSeconds == nil || seconds < challenge.bestTimeSeconds! {
            challenge.bestTimeSeconds = seconds
            if let encoded = try? JSONEncoder().encode(challenge) {
                storage.setData(box: Self.boxName, key: key, data: encoded)
            }
        }
    }

    private func todayKey(_ date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(comps.year ?? 2026)-\(comps.month ?? 1)-\(comps.day ?? 1)"
    }
}

final class SettingsRepository: ObservableObject {
    private static let boxName = "settings_box"
    private static let key = "settings_data"

    private let storage: StorageService
    @Published private(set) var settings: SettingsState

    init(storage: StorageService = UserDefaultsStorageService()) {
        self.storage = storage
        let loaded: SettingsState
        if let data = storage.getData(box: Self.boxName, key: Self.key),
           let decoded = try? JSONDecoder().decode(SettingsState.self, from: data) {
            loaded = decoded
        } else {
            loaded = SettingsState()
        }
        self.settings = loaded
        applyAudioFlags(loaded)
    }

    private func save(_ state: SettingsState) {
        self.settings = state
        if let data = try? JSONEncoder().encode(state) {
            storage.setData(box: Self.boxName, key: Self.key, data: data)
        }
        applyAudioFlags(state)
    }

    private func applyAudioFlags(_ state: SettingsState) {
        SoundService.shared.setMusicEnabled(state.musicEnabled)
        SoundService.shared.setMuted(!state.sfxEnabled)
        SoundService.shared.setCatVoiceEnabled(state.catVoiceEnabled)
        SoundService.shared.setHapticEnabled(state.hapticEnabled)
    }

    func setMusicEnabled(_ enabled: Bool) {
        var s = settings
        s.musicEnabled = enabled
        save(s)
    }

    func setSfxEnabled(_ enabled: Bool) {
        var s = settings
        s.sfxEnabled = enabled
        save(s)
    }

    func setCatVoiceEnabled(_ enabled: Bool) {
        var s = settings
        s.catVoiceEnabled = enabled
        save(s)
    }

    func setHapticEnabled(_ enabled: Bool) {
        var s = settings
        s.hapticEnabled = enabled
        save(s)
    }

    func setPatternMode(_ enabled: Bool) {
        var s = settings
        s.patternMode = enabled
        save(s)
    }
}
