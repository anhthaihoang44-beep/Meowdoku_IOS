import Foundation

struct SolverResult {
    let solutions: [[CellPos]]
    let branchCount: Int
    let estimatedDifficulty: Difficulty

    var hasUniqueSolution: Bool { solutions.count == 1 }
    var hasNoSolution: Bool { solutions.isEmpty }
    var hasMultipleSolutions: Bool { solutions.count > 1 }
}

enum BacktrackingSolver {
    static func solve(
        n: Int,
        regionMap: [Int],
        givens: [CellPos] = [],
        maxSolutions: Int = 2
    ) -> SolverResult {
        var solutions: [[CellPos]] = []
        var currentQueens = Array(repeating: -1, count: n)
        var branches = 0

        var givenMap: [Int: Int] = [:]
        var givenColsMask = 0
        var givenRegionsMask = 0

        for g in givens {
            if givenMap[g.row] != nil { return emptyResult() }
            if (givenColsMask & (1 << g.col)) != 0 { return emptyResult() }

            let reg = regionMap[g.toIndex(n: n)]
            if (givenRegionsMask & (1 << reg)) != 0 { return emptyResult() }

            for other in givens {
                if g != other && g.isAdjacent8(other) { return emptyResult() }
            }

            givenMap[g.row] = g.col
            givenColsMask |= (1 << g.col)
            givenRegionsMask |= (1 << reg)
        }

        func search(row: Int, usedColsMask: Int, usedRegionsMask: Int) {
            if solutions.count >= maxSolutions { return }

            if row == n {
                solutions.append((0..<n).map { r in CellPos(row: r, col: currentQueens[r]) })
                return
            }

            if let givenCol = givenMap[row] {
                let reg = regionMap[row * n + givenCol]
                if (usedColsMask & (1 << givenCol)) != 0 { return }
                if (usedRegionsMask & (1 << reg)) != 0 { return }
                if row > 0 && abs(currentQueens[row - 1] - givenCol) <= 1 { return }

                currentQueens[row] = givenCol
                search(
                    row: row + 1,
                    usedColsMask: usedColsMask | (1 << givenCol),
                    usedRegionsMask: usedRegionsMask | (1 << reg)
                )
                currentQueens[row] = -1
                return
            }

            var validCols: [Int] = []
            for c in 0..<n {
                if (usedColsMask & (1 << c)) != 0 { continue }
                let reg = regionMap[row * n + c]
                if (usedRegionsMask & (1 << reg)) != 0 { continue }
                if row > 0 && abs(currentQueens[row - 1] - c) <= 1 { continue }
                validCols.append(c)
            }

            if validCols.count > 1 {
                branches += (validCols.count - 1)
            }

            for col in validCols {
                let reg = regionMap[row * n + col]
                currentQueens[row] = col
                search(
                    row: row + 1,
                    usedColsMask: usedColsMask | (1 << col),
                    usedRegionsMask: usedRegionsMask | (1 << reg)
                )
                currentQueens[row] = -1

                if solutions.count >= maxSolutions { return }
            }
        }

        search(row: 0, usedColsMask: 0, usedRegionsMask: 0)

        let difficulty: Difficulty
        if branches <= 1 {
            difficulty = .easy
        } else if branches <= 4 {
            difficulty = .medium
        } else if branches <= 9 {
            difficulty = .hard
        } else {
            difficulty = .expert
        }

        return SolverResult(
            solutions: solutions,
            branchCount: branches,
            estimatedDifficulty: difficulty
        )
    }

    private static func emptyResult() -> SolverResult {
        SolverResult(solutions: [], branchCount: 0, estimatedDifficulty: .easy)
    }

    static func hasUniqueSolution(
        n: Int,
        regionMap: [Int],
        givens: [CellPos] = []
    ) -> Bool {
        solve(n: n, regionMap: regionMap, givens: givens, maxSolutions: 2).hasUniqueSolution
    }
}
