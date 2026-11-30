import Foundation

protocol StorageService {
    func getData(box: String, key: String) -> Data?
    func setData(box: String, key: String, data: Data)
    func remove(box: String, key: String)
    func clear(box: String)
}

final class UserDefaultsStorageService: StorageService {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    private func scopedKey(box: String, key: String) -> String {
        "\(box).\(key)"
    }

    func getData(box: String, key: String) -> Data? {
        defaults.data(forKey: scopedKey(box: box, key: key))
    }

    func setData(box: String, key: String, data: Data) {
        defaults.set(data, forKey: scopedKey(box: box, key: key))
    }

    func remove(box: String, key: String) {
        defaults.removeObject(forKey: scopedKey(box: box, key: key))
    }

    func clear(box: String) {
        let prefix = "\(box)."
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(prefix) {
            defaults.removeObject(forKey: key)
        }
    }
}

final class InMemoryStorageService: StorageService {
    private var boxes: [String: [String: Data]] = [:]

    func getData(box: String, key: String) -> Data? {
        boxes[box]?[key]
    }

    func setData(box: String, key: String, data: Data) {
        var map = boxes[box] ?? [:]
        map[key] = data
        boxes[box] = map
    }

    func remove(box: String, key: String) {
        boxes[box]?.removeValue(forKey: key)
    }

    func clear(box: String) {
        boxes[box] = nil
    }
}

struct GameProgress: Codable, Equatable {
    var currentLevel: Int = 1
    var highestLevelUnlocked: Int = 1
    var totalScore: Int = 0
    var autoPlaceBoosters: Int = 5
    var hintBoosters: Int = 5
    var undoBoosters: Int = 0
    var autoXAfterQueen: Bool = true
    var levelHighScores: [Int: Int] = [:]
    var levelBestTimesSeconds: [Int: Int] = [:]
}

struct UserProfile: Codable, Equatable {
    var id: String
    var avatarIndex: Int = 0
    var frameIndex: Int = 0
    var catSkinIndex: Int = 0
}

struct StreakInfo: Codable, Equatable {
    var currentStreak: Int = 0
    var bestStreak: Int = 0
    var lastPlayedDate: String = ""
}

struct DailyChallenge: Codable, Equatable {
    var levelNumber: Int
    var seed: String
    var bestTimeSeconds: Int? = nil
}

struct SettingsState: Codable, Equatable {
    var musicEnabled: Bool = true
    var sfxEnabled: Bool = true
    var catVoiceEnabled: Bool = true
    var hapticEnabled: Bool = true
    var patternMode: Bool = true
}
