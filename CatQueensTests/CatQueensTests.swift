import XCTest
@testable import CatQueens

final class CatQueensTests: XCTestCase {
    func testCellPosIndexAndAdjacency() {
        let pos = CellPos(row: 2, col: 3)
        XCTAssertEqual(pos.toIndex(n: 5), 13)
        XCTAssertEqual(CellPos.fromIndex(13, n: 5), pos)

        let center = CellPos(row: 2, col: 2)
        XCTAssertFalse(center.isAdjacent8(CellPos(row: 2, col: 2)))
        XCTAssertTrue(center.isAdjacent8(CellPos(row: 1, col: 2)))
        XCTAssertTrue(center.isAdjacent8(CellPos(row: 1, col: 1)))
        XCTAssertFalse(center.isAdjacent8(CellPos(row: 0, col: 0)))

        XCTAssertEqual(CellPos(row: 0, col: 0).neighbors4(n: 5).count, 2)
        XCTAssertEqual(CellPos(row: 0, col: 2).neighbors4(n: 5).count, 3)
        XCTAssertEqual(center.neighbors4(n: 5).count, 4)
        XCTAssertEqual(CellPos(row: 0, col: 0).neighbors8(n: 5).count, 3)
        XCTAssertEqual(CellPos(row: 0, col: 2).neighbors8(n: 5).count, 5)
        XCTAssertEqual(center.neighbors8(n: 5).count, 8)
    }

    func testLevelProgressionSizesAndGivens() {
        for l in 1...5 { XCTAssertEqual(LevelProgression.getGridSize(levelNumber: l), 4) }
        for l in 6...12 { XCTAssertEqual(LevelProgression.getGridSize(levelNumber: l), 5) }
        for l in 13...25 { XCTAssertEqual(LevelProgression.getGridSize(levelNumber: l), 6) }
        for l in 26...45 { XCTAssertEqual(LevelProgression.getGridSize(levelNumber: l), 7) }
        for l in 46...70 { XCTAssertEqual(LevelProgression.getGridSize(levelNumber: l), 8) }
        XCTAssertEqual(LevelProgression.getGridSize(levelNumber: 71), 9)
        XCTAssertEqual(LevelProgression.getGivenCount(levelNumber: 1), 1)
        XCTAssertEqual(LevelProgression.getGivenCount(levelNumber: 2), 0)
    }

    func testRuleCheckerAndScoreCalculator() {
        let regionMap = [
            0, 0, 1, 1,
            0, 0, 1, 1,
            2, 2, 3, 3,
            2, 2, 3, 3,
        ]
        let valid = [CellPos(row: 0, col: 1), CellPos(row: 1, col: 3), CellPos(row: 2, col: 0), CellPos(row: 3, col: 2)]
        XCTAssertTrue(RuleChecker.isSolved(n: 4, regionMap: regionMap, queens: valid))

        let rowBad = [CellPos(row: 0, col: 1), CellPos(row: 0, col: 3), CellPos(row: 2, col: 0), CellPos(row: 3, col: 2)]
        XCTAssertFalse(RuleChecker.isSolved(n: 4, regionMap: regionMap, queens: rowBad))

        let score = ScoreCalculator.calculate(n: 6, elapsedSeconds: 100, livesLeft: 3, hintsUsed: 0)
        XCTAssertEqual(score.timeBonus, 800)
        XCTAssertEqual(score.livesBonus, 300)
        XCTAssertEqual(score.totalScore, 1700)
    }

    func testLevelGeneratorProducesUniqueLevels() {
        for lvlNum in [1, 7, 15, 28, 50, 75] {
            let expectedN = LevelProgression.getGridSize(levelNumber: lvlNum)
            let level = LevelGenerator.generateLevel(levelNumber: lvlNum)
            XCTAssertEqual(level.n, expectedN)
            XCTAssertEqual(level.solution.count, expectedN)
            XCTAssertEqual(Set(level.regionMap).count, expectedN)
            XCTAssertTrue(RuleChecker.isSolved(n: level.n, regionMap: level.regionMap, queens: level.solution))
            XCTAssertTrue(BacktrackingSolver.hasUniqueSolution(n: level.n, regionMap: level.regionMap, givens: level.givens))
        }

        let levelA = LevelGenerator.generateLevel(levelNumber: 42, seedOverride: 12345)
        let levelB = LevelGenerator.generateLevel(levelNumber: 42, seedOverride: 12345)
        XCTAssertEqual(levelA, levelB)
    }

    func testProgressRepositoryAndGameViewModel() {
        let storage = InMemoryStorageService()
        let repo = LocalProgressRepository(storage: storage)
        XCTAssertEqual(repo.loadProgress().autoPlaceBoosters, 5)

        repo.recordLevelVictory(levelNumber: 20, score: 1500, timeSeconds: 90)
        XCTAssertEqual(repo.loadProgress().highestLevelUnlocked, 21)
        XCTAssertEqual(repo.loadProgress().undoBoosters, 3)

        let level1 = LevelGenerator.generateLevel(levelNumber: 1)
        let vm = GameViewModel(initialLevel: level1, progressRepo: repo, enableTimer: false)
        XCTAssertEqual(vm.state.lives, 3)
        XCTAssertEqual(vm.state.status, .playing)

        let target = CellPos(row: 0, col: 0) == level1.givens.first ? CellPos(row: 0, col: 1) : CellPos(row: 0, col: 0)
        vm.tapCell(target)
        XCTAssertEqual(vm.state.getMarkAt(target), .xMark)
        vm.tapCell(target)
        XCTAssertEqual(vm.state.getMarkAt(target), .empty)

        XCTAssertTrue(vm.useHint())
        XCTAssertNotNil(vm.state.highlightedCell)

        for q in level1.solution where !level1.givens.contains(q) {
            vm.doubleTapCell(q)
        }
        XCTAssertEqual(vm.state.status, .won)
        XCTAssertGreaterThan(vm.state.score, 300)
    }
}
