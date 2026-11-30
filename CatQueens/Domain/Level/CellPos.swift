import Foundation

struct CellPos: Hashable, Codable, Equatable {
    let row: Int
    let col: Int

    func toIndex(n: Int) -> Int {
        row * n + col
    }

    static func fromIndex(_ index: Int, n: Int) -> CellPos {
        CellPos(row: index / n, col: index % n)
    }

    func isAdjacent8(_ other: CellPos) -> Bool {
        let dr = abs(row - other.row)
        let dc = abs(col - other.col)
        return dr <= 1 && dc <= 1 && !(dr == 0 && dc == 0)
    }

    func neighbors4(n: Int) -> [CellPos] {
        var list: [CellPos] = []
        if row > 0 { list.append(CellPos(row: row - 1, col: col)) }
        if row < n - 1 { list.append(CellPos(row: row + 1, col: col)) }
        if col > 0 { list.append(CellPos(row: row, col: col - 1)) }
        if col < n - 1 { list.append(CellPos(row: row, col: col + 1)) }
        return list
    }

    func neighbors8(n: Int) -> [CellPos] {
        var list: [CellPos] = []
        for dr in -1...1 {
            for dc in -1...1 {
                if dr == 0 && dc == 0 { continue }
                let nr = row + dr
                let nc = col + dc
                if nr >= 0 && nr < n && nc >= 0 && nc < n {
                    list.append(CellPos(row: nr, col: nc))
                }
            }
        }
        return list
    }

    var formattedDescription: String {
        "(\(row), \(col))"
    }
}
