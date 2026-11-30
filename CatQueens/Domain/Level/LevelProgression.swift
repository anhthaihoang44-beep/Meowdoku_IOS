import Foundation

enum LevelProgression {
    static let maxGridSize = 9
    static let minGridSize = 4

    static func getGridSize(levelNumber: Int) -> Int {
        if levelNumber <= 5 { return 4 }
        if levelNumber <= 12 { return 5 }
        if levelNumber <= 25 { return 6 }
        if levelNumber <= 45 { return 7 }
        if levelNumber <= 70 { return 8 }
        return 9
    }

    static func getGivenCount(levelNumber: Int) -> Int {
        levelNumber == 1 ? 1 : 0
    }

    static func getExpectedDifficulty(levelNumber: Int) -> Difficulty {
        if levelNumber <= 5 { return .easy }
        if levelNumber <= 20 { return .medium }
        if levelNumber <= 50 { return .hard }
        return .expert
    }
}
