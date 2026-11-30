import Foundation

enum CellMark: Equatable {
    case empty
    case queen
    case xMark
    case autoXMark

    var isX: Bool {
        self == .xMark || self == .autoXMark
    }

    var isQueen: Bool {
        self == .queen
    }

    var isEmpty: Bool {
        self == .empty
    }
}

enum GameStatus: Equatable {
    case playing
    case won
    case lost
}

struct GameState: Equatable {
    var level: LevelConfig
    var marks: [CellPos: CellMark]
    var lives: Int = 3
    var maxLives: Int = 3
    var score: Int = 0
    var elapsedSeconds: Int = 0
    var status: GameStatus = .playing
    var lastErrorCell: CellPos? = nil
    var lastSuccessCell: CellPos? = nil
    var errorKey: Int = 0
    var autoXAfterQueen: Bool = true
    var autoPlaceRemaining: Int = 5
    var hintsRemaining: Int = 5
    var hintsUsedCount: Int = 0
    var highlightedCell: CellPos? = nil
    var hintExplanation: String? = nil

    func getMarkAt(_ pos: CellPos) -> CellMark {
        marks[pos] ?? .empty
    }

    func isGiven(_ pos: CellPos) -> Bool {
        level.givens.contains(pos)
    }

    var queensPlacedCount: Int {
        marks.values.filter { $0 == .queen }.count
    }

    var completedRegions: Set<Int> {
        var result = Set<Int>()
        for (pos, mark) in marks where mark == .queen {
            result.insert(level.getRegionAt(pos))
        }
        return result
    }
}
