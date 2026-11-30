import Foundation

enum Difficulty: String, Codable {
    case easy
    case medium
    case hard
    case expert

    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        case .expert: return "Expert"
        }
    }
}

struct LevelConfig: Codable, Equatable {
    let levelNumber: Int
    let n: Int
    let seed: Int
    let regionMap: [Int]
    let givens: [CellPos]
    let solution: [CellPos]
    let difficulty: Difficulty

    func getRegion(row: Int, col: Int) -> Int {
        regionMap[row * n + col]
    }

    func getRegionAt(_ pos: CellPos) -> Int {
        regionMap[pos.toIndex(n: n)]
    }
}
