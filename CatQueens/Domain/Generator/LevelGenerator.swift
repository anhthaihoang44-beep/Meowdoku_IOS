import Foundation

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: Int) {
        let raw = UInt64(bitPattern: Int64(seed))
        self.state = raw == 0 ? 0x9E3779B97F4A7C15 : raw
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func nextInt(_ upperBound: Int) -> Int {
        precondition(upperBound > 0)
        return Int(next() % UInt64(upperBound))
    }
}

enum LevelGenerator {
    static func generateLevel(
        levelNumber: Int,
        seedOverride: Int? = nil
    ) -> LevelConfig {
        let seed = seedOverride ?? (levelNumber * 10007 + 42)
        let n = LevelProgression.getGridSize(levelNumber: levelNumber)
        let targetGivensCount = LevelProgression.getGivenCount(levelNumber: levelNumber)

        var rng = SeededRandomNumberGenerator(seed: seed)

        for attempt in 0..<500 {
            guard let queens = generateValidQueens(n: n, rng: &rng) else { continue }

            var capacities = (0..<n).map { i -> Int in
                if i < 2 {
                    return rng.nextInt(2) + 2
                }
                return rng.nextInt(n) + 3
            }
            capacities.shuffle(using: &rng)

            guard let regionMap = growRegions(n: n, queens: queens, capacities: capacities, rng: &rng) else {
                continue
            }

            if targetGivensCount > 0 {
                for q in queens {
                    let res = BacktrackingSolver.solve(
                        n: n,
                        regionMap: regionMap,
                        givens: [q],
                        maxSolutions: 2
                    )
                    if res.hasUniqueSolution {
                        return LevelConfig(
                            levelNumber: levelNumber,
                            n: n,
                            seed: seed,
                            regionMap: regionMap,
                            givens: [q],
                            solution: queens,
                            difficulty: .easy
                        )
                    }
                }
                continue
            }

            let res0 = BacktrackingSolver.solve(
                n: n,
                regionMap: regionMap,
                maxSolutions: 2
            )
            if res0.hasUniqueSolution {
                return LevelConfig(
                    levelNumber: levelNumber,
                    n: n,
                    seed: seed,
                    regionMap: regionMap,
                    givens: [],
                    solution: queens,
                    difficulty: res0.estimatedDifficulty
                )
            }

            if attempt > (n <= 6 ? 40 : 15) {
                for q in queens {
                    let res1 = BacktrackingSolver.solve(
                        n: n,
                        regionMap: regionMap,
                        givens: [q],
                        maxSolutions: 2
                    )
                    if res1.hasUniqueSolution {
                        return LevelConfig(
                            levelNumber: levelNumber,
                            n: n,
                            seed: seed,
                            regionMap: regionMap,
                            givens: [q],
                            solution: queens,
                            difficulty: res1.estimatedDifficulty
                        )
                    }
                }
            }

            if n >= 8 && attempt > 50 {
                for i in 0..<n {
                    for j in (i + 1)..<n {
                        let givens = [queens[i], queens[j]]
                        let res2 = BacktrackingSolver.solve(
                            n: n,
                            regionMap: regionMap,
                            givens: givens,
                            maxSolutions: 2
                        )
                        if res2.hasUniqueSolution {
                            return LevelConfig(
                                levelNumber: levelNumber,
                                n: n,
                                seed: seed,
                                regionMap: regionMap,
                                givens: givens,
                                solution: queens,
                                difficulty: res2.estimatedDifficulty
                            )
                        }
                    }
                }
            }
        }

        return generateFallbackLevel(levelNumber: levelNumber, n: n, seed: seed)
    }

    private static func generateValidQueens(n: Int, rng: inout SeededRandomNumberGenerator) -> [CellPos]? {
        var cols = Array(repeating: -1, count: n)

        func placeRow(_ row: Int, _ usedColsMask: Int) -> Bool {
            if row == n { return true }

            var candidates: [Int] = []
            for c in 0..<n {
                if (usedColsMask & (1 << c)) != 0 { continue }
                if row > 0 && abs(cols[row - 1] - c) <= 1 { continue }
                candidates.append(c)
            }

            candidates.shuffle(using: &rng)

            for c in candidates {
                cols[row] = c
                if placeRow(row + 1, usedColsMask | (1 << c)) {
                    return true
                }
                cols[row] = -1
            }

            return false
        }

        if placeRow(0, 0) {
            return (0..<n).map { r in CellPos(row: r, col: cols[r]) }
        }
        return nil
    }

    private static func growRegions(
        n: Int,
        queens: [CellPos],
        capacities: [Int],
        rng: inout SeededRandomNumberGenerator
    ) -> [Int]? {
        let totalCells = n * n
        var regionMap = Array(repeating: -1, count: totalCells)
        var regionSizes = Array(repeating: 0, count: n)
        var frontiers = Array(repeating: [CellPos](), count: n)

        for i in 0..<n {
            let q = queens[i]
            let idx = q.toIndex(n: n)
            regionMap[idx] = i
            regionSizes[i] = 1
            for nb in q.neighbors4(n: n) {
                frontiers[i].append(nb)
            }
        }

        var assignedCount = n

        while assignedCount < totalCells {
            var eligible: [Int] = []
            for i in 0..<n {
                frontiers[i].removeAll { regionMap[$0.toIndex(n: n)] != -1 }
                if !frontiers[i].isEmpty && regionSizes[i] < capacities[i] {
                    eligible.append(i)
                }
            }

            if eligible.isEmpty {
                for i in 0..<n {
                    if !frontiers[i].isEmpty {
                        eligible.append(i)
                    }
                }
            }

            if eligible.isEmpty { break }

            let chosenReg = eligible[rng.nextInt(eligible.count)]
            let cell = frontiers[chosenReg].remove(at: rng.nextInt(frontiers[chosenReg].count))
            let idx = cell.toIndex(n: n)

            if regionMap[idx] == -1 {
                regionMap[idx] = chosenReg
                regionSizes[chosenReg] += 1
                assignedCount += 1
                for nb in cell.neighbors4(n: n) {
                    if regionMap[nb.toIndex(n: n)] == -1 {
                        frontiers[chosenReg].append(nb)
                    }
                }
            }
        }

        for i in 0..<totalCells {
            if regionMap[i] == -1 {
                let pos = CellPos.fromIndex(i, n: n)
                for nb in pos.neighbors4(n: n) {
                    let r = regionMap[nb.toIndex(n: n)]
                    if r != -1 {
                        regionMap[i] = r
                        break
                    }
                }
            }
        }

        if regionMap.contains(-1) { return nil }

        for r in 0..<n {
            var cells: [CellPos] = []
            for i in 0..<totalCells {
                if regionMap[i] == r {
                    cells.append(CellPos.fromIndex(i, n: n))
                }
            }
            guard let first = cells.first else { return nil }

            var visited: Set<CellPos> = [first]
            var queue: [CellPos] = [first]
            var head = 0
            while head < queue.count {
                let curr = queue[head]
                head += 1
                for nb in curr.neighbors4(n: n) {
                    if regionMap[nb.toIndex(n: n)] == r && !visited.contains(nb) {
                        visited.insert(nb)
                        queue.append(nb)
                    }
                }
            }
            if visited.count != cells.count { return nil }
        }

        return regionMap
    }

    private static func generateFallbackLevel(levelNumber: Int, n: Int, seed: Int) -> LevelConfig {
        var cols = (0..<n).map { i in (i * 2 + (i >= n / 2 ? 1 : 0)) % n }
        for r in 0..<(n - 1) {
            if abs(cols[r] - cols[r + 1]) <= 1 {
                cols.swapAt(r + 1, n - 1)
            }
        }
        let queens = (0..<n).map { r in CellPos(row: r, col: cols[r]) }
        let regionMap = (0..<(n * n)).map { i in i / n }

        return LevelConfig(
            levelNumber: levelNumber,
            n: n,
            seed: seed,
            regionMap: regionMap,
            givens: Array(queens.prefix(max(0, n - 2))),
            solution: queens,
            difficulty: .easy
        )
    }
}
