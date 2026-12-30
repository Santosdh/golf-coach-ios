import Foundation

/// Unofficial World Handicap System-style calculator.
///
/// Implemented:
/// - Score Differential = (113 / Slope) × (Adjusted Gross Score − Course Rating)
/// - Net double bogey adjusted gross once an index exists; par + 5 before that
/// - WHS table for 3...20 scores, including the −2.0 / −1.0 early-record adjustments
/// - Best 8 of the most recent 20 differentials
/// - Maximum index of 54.0
///
/// Documented simplifications (this is **not** an official Handicap Index):
/// - Playing Conditions Calculation is always 0
/// - Soft cap, hard cap, and exceptional-score reductions are not applied
/// - Only completed 18-hole rounds are acceptable scores
/// - 9-hole expected-score conversion is not applied
/// - PCC, committee adjustments, and Low Handicap Index are omitted
public enum HandicapEngine {
    public static let maximumIndex = 54.0
    public static let minimumScoresForIndex = 3
    public static let scoringRecordLimit = 20
    public static let standardSlope = 113.0

    /// Differentials and the current unofficial index for a set of rounds.
    public static func snapshot(rounds: [Round]) -> HandicapSnapshot {
        let differentials = scoreDifferentials(rounds: rounds)
        let current = handicapIndex(from: differentials.map(\.differential))
        let history = history(from: differentials)
        return HandicapSnapshot(differentials: differentials, current: current, history: history)
    }

    /// Chronological differentials for acceptable 18-hole rounds.
    public static func scoreDifferentials(rounds: [Round]) -> [ScoreDifferential] {
        let acceptable = rounds
            .filter { $0.isComplete && $0.isEighteenHole }
            .sorted { lhs, rhs in
                if lhs.date == rhs.date { return lhs.id.uuidString < rhs.id.uuidString }
                return lhs.date < rhs.date
            }

        var posted: [ScoreDifferential] = []
        for round in acceptable {
            let prior = handicapIndex(from: posted.map(\.differential))
            let indexBefore = prior.index
            let adjusted = adjustedGrossScore(for: round, handicapIndex: indexBefore)
            let differential = scoreDifferential(
                adjustedGrossScore: adjusted.score,
                courseRating: round.courseRating,
                slope: round.slope
            )
            posted.append(
                ScoreDifferential(
                    roundID: round.id,
                    date: round.date,
                    courseName: round.courseName,
                    teeName: round.teeName,
                    grossScore: round.grossScore,
                    adjustedGrossScore: adjusted.score,
                    courseRating: round.courseRating,
                    slope: round.slope,
                    differential: differential,
                    handicapIndexBeforeRound: indexBefore,
                    usedParPlusFiveCap: adjusted.usedParPlusFive
                )
            )
        }
        return posted
    }

    /// `(113 / slope) × (adjustedGross − courseRating)`, rounded to a tenth.
    public static func scoreDifferential(
        adjustedGrossScore: Int,
        courseRating: Double,
        slope: Int,
        pcc: Double = 0
    ) -> Double {
        let safeSlope = max(slope, 1)
        let raw = (standardSlope / Double(safeSlope)) * (Double(adjustedGrossScore) - courseRating - pcc)
        return WHSRounding.nearestTenth(raw)
    }

    /// Unofficial Handicap Index from chronological differentials (oldest first).
    public static func handicapIndex(from chronologicalDifferentials: [Double]) -> HandicapIndexResult {
        let record = Array(chronologicalDifferentials.suffix(scoringRecordLimit))
        let count = record.count

        guard count >= minimumScoresForIndex else {
            return HandicapIndexResult(
                index: nil,
                differentialsUsed: 0,
                differentialsAvailable: count,
                adjustment: 0,
                scoringRecordCount: count,
                needsMoreRounds: true
            )
        }

        let selection = selection(forScoreCount: count)
        let best = Array(record.sorted().prefix(selection.count))
        let average = best.reduce(0, +) / Double(best.count)
        var index = WHSRounding.nearestTenth(average + selection.adjustment)
        if index > maximumIndex {
            index = maximumIndex
        }

        return HandicapIndexResult(
            index: index,
            differentialsUsed: selection.count,
            differentialsAvailable: count,
            adjustment: selection.adjustment,
            scoringRecordCount: count,
            needsMoreRounds: false
        )
    }

    /// WHS Rule 5.2a / 5.2b selection table.
    public static func selection(forScoreCount count: Int) -> (count: Int, adjustment: Double) {
        switch count {
        case 3: return (1, -2.0)
        case 4: return (1, -1.0)
        case 5: return (1, 0)
        case 6: return (2, -1.0)
        case 7, 8: return (2, 0)
        case 9, 10, 11: return (3, 0)
        case 12, 13, 14: return (4, 0)
        case 15, 16: return (5, 0)
        case 17, 18: return (6, 0)
        case 19: return (7, 0)
        default:
            if count >= 20 { return (8, 0) }
            return (0, 0)
        }
    }

    public static func courseHandicap(
        handicapIndex: Double,
        slope: Int,
        courseRating: Double,
        par: Int
    ) -> Int {
        let raw = handicapIndex * (Double(slope) / standardSlope) + (courseRating - Double(par))
        return WHSRounding.nearestWhole(raw)
    }

    /// Strokes received on a hole. Negative values are strokes given back by a plus handicap.
    public static func strokesReceived(
        courseHandicap: Int,
        strokeIndex: Int,
        holeCount: Int
    ) -> Int {
        let holes = max(holeCount, 1)
        let index = min(max(strokeIndex, 1), holes)

        if courseHandicap >= 0 {
            let base = courseHandicap / holes
            let remainder = courseHandicap % holes
            return base + (index <= remainder ? 1 : 0)
        } else {
            let give = -courseHandicap
            let base = give / holes
            let remainder = give % holes
            let givenHere = base + (index > holes - remainder ? 1 : 0)
            return -givenHere
        }
    }

    public static func adjustedGrossScore(
        for round: Round,
        handicapIndex: Double?
    ) -> (score: Int, usedParPlusFive: Bool) {
        if let handicapIndex {
            let courseHandicap = courseHandicap(
                handicapIndex: handicapIndex,
                slope: round.slope,
                courseRating: round.courseRating,
                par: round.totalPar
            )
            let capped = round.holes.reduce(0) { total, hole in
                let maxScore = netDoubleBogeyMaximum(
                    par: hole.par,
                    courseHandicap: courseHandicap,
                    strokeIndex: round.strokeIndex(forHole: hole.holeNumber),
                    holeCount: round.holeCount
                )
                return total + min(hole.score, maxScore)
            }
            return (capped, false)
        } else {
            let capped = round.holes.reduce(0) { total, hole in
                total + min(hole.score, hole.par + 5)
            }
            return (capped, true)
        }
    }

    public static func netDoubleBogeyMaximum(
        par: Int,
        courseHandicap: Int,
        strokeIndex: Int,
        holeCount: Int
    ) -> Int {
        let received = strokesReceived(
            courseHandicap: courseHandicap,
            strokeIndex: strokeIndex,
            holeCount: holeCount
        )
        // WHS: if Course Handicap > 54 and the player receives 4 or more strokes, max is par + 5.
        if courseHandicap > 54 && received >= 4 {
            return par + 5
        }
        return par + 2 + received
    }

    private static func history(from differentials: [ScoreDifferential]) -> [HandicapHistoryPoint] {
        var history: [HandicapHistoryPoint] = []
        var running: [Double] = []
        for differential in differentials {
            running.append(differential.differential)
            let result = handicapIndex(from: running)
            if let index = result.index {
                history.append(
                    HandicapHistoryPoint(
                        id: differential.roundID,
                        date: differential.date,
                        index: index,
                        differential: differential.differential
                    )
                )
            }
        }
        return history
    }
}
