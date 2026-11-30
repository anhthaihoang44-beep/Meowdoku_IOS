import Foundation

enum RuleViolationType {
    case row
    case column
    case region
    case adjacency
}

struct RuleViolation {
    let type: RuleViolationType
    let message: String
    let involvedCells: [CellPos]
}

enum RuleChecker {
    static func checkCandidateConflict(
        n: Int,
        regionMap: [Int],
        existingQueens: [CellPos],
        candidate: CellPos
    ) -> RuleViolation? {
        let candidateRegion = regionMap[candidate.toIndex(n: n)]

        for q in existingQueens {
            if q == candidate { continue }

            if q.row == candidate.row {
                return RuleViolation(
                    type: .row,
                    message: "Row \(candidate.row + 1) already has a cat.",
                    involvedCells: [q, candidate]
                )
            }

            if q.col == candidate.col {
                return RuleViolation(
                    type: .column,
                    message: "Col \(candidate.col + 1) already has a cat.",
                    involvedCells: [q, candidate]
                )
            }

            let qRegion = regionMap[q.toIndex(n: n)]
            if qRegion == candidateRegion {
                return RuleViolation(
                    type: .region,
                    message: "This color region already has a cat.",
                    involvedCells: [q, candidate]
                )
            }

            if candidate.isAdjacent8(q) {
                return RuleViolation(
                    type: .adjacency,
                    message: "Cats cannot touch each other (including diagonals).",
                    involvedCells: [q, candidate]
                )
            }
        }

        return nil
    }

    static func findAllViolations(
        n: Int,
        regionMap: [Int],
        queens: [CellPos]
    ) -> [RuleViolation] {
        var violations: [RuleViolation] = []

        // Check rows
        let rowMap = Dictionary(grouping: queens, by: { $0.row })
        for (row, list) in rowMap where list.count > 1 {
            violations.append(
                RuleViolation(
                    type: .row,
                    message: "Row \(row + 1) has more than 1 cat.",
                    involvedCells: list
                )
            )
        }

        // Check columns
        let colMap = Dictionary(grouping: queens, by: { $0.col })
        for (col, list) in colMap where list.count > 1 {
            violations.append(
                RuleViolation(
                    type: .column,
                    message: "Col \(col + 1) has more than 1 cat.",
                    involvedCells: list
                )
            )
        }

        // Check regions
        let regMap = Dictionary(grouping: queens, by: { regionMap[$0.toIndex(n: n)] })
        for (regId, list) in regMap where list.count > 1 {
            violations.append(
                RuleViolation(
                    type: .region,
                    message: "Color region \(regId + 1) has more than 1 cat.",
                    involvedCells: list
                )
            )
        }

        // Check 8-way adjacency
        for i in 0..<queens.count {
            for j in (i + 1)..<queens.count {
                if queens[i].isAdjacent8(queens[j]) {
                    violations.append(
                        RuleViolation(
                            type: .adjacency,
                            message: "Two cats touch each other at \(queens[i].formattedDescription) and \(queens[j].formattedDescription).",
                            involvedCells: [queens[i], queens[j]]
                        )
                    )
                }
            }
        }

        return violations
    }

    static func isSolved(
        n: Int,
        regionMap: [Int],
        queens: [CellPos]
    ) -> Bool {
        if queens.count != n { return false }
        return findAllViolations(n: n, regionMap: regionMap, queens: queens).isEmpty
    }
}
