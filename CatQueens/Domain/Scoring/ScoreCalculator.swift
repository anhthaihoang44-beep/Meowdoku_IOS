import Foundation

struct ScoreBreakdown {
    let baseScore: Int
    let timeBonus: Int
    let livesBonus: Int
    let hintPenalty: Int
    let totalScore: Int
}

enum ScoreCalculator {
    static func calculate(
        n: Int,
        elapsedSeconds: Int,
        livesLeft: Int,
        hintsUsed: Int
    ) -> ScoreBreakdown {
        let base = n * 100
        let secondsRemaining = max(0, 300 - elapsedSeconds)
        let multiplier = (n / 2) + 1
        let time = secondsRemaining * multiplier
        let lives = max(0, livesLeft) * 100
        let penalty = max(0, hintsUsed) * 50
        let total = max(100, base + time + lives - penalty)

        return ScoreBreakdown(
            baseScore: base,
            timeBonus: time,
            livesBonus: lives,
            hintPenalty: penalty,
            totalScore: total
        )
    }
}
