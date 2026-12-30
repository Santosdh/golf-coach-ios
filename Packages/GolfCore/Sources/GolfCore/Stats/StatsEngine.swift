import Foundation

/// Pure functions that derive scoring statistics from raw hole-by-hole data.
public enum StatsEngine {
    /// Stats for one round. Incomplete rounds still produce hole-based rates.
    public static func stats(for round: Round) -> RoundStats {
        stats(for: round.holes)
    }

    public static func stats(for holes: [HoleScore]) -> RoundStats {
        var result = RoundStats()
        result.holesPlayed = holes.count

        for hole in holes {
            result.grossScore += hole.score
            result.totalPar += hole.par
            result.putts += hole.putts
            result.penaltyStrokes += hole.penaltyStrokes

            if hole.fairway.isApplicable {
                result.fairwaysPossible += 1
                if hole.fairway.isHit {
                    result.fairwaysHit += 1
                }
            }

            if hole.gir {
                result.greensInRegulation += 1
                result.puttsOnGIR += hole.putts
            } else {
                result.missedGIR += 1
                if isUpAndDown(hole) {
                    result.upAndDowns += 1
                }
            }

            if hole.putts >= 3 {
                result.threePutts += 1
            }

            if hole.sandShots > 0 {
                result.sandHoles += 1
                if isSandSave(hole) {
                    result.sandSaves += 1
                }
            }

            switch hole.par {
            case 3:
                result.par3Holes += 1
                result.par3Strokes += hole.score
            case 4:
                result.par4Holes += 1
                result.par4Strokes += hole.score
            case 5:
                result.par5Holes += 1
                result.par5Strokes += hole.score
            default:
                break
            }
        }

        result.scoreVsPar = result.grossScore - result.totalPar
        return result
    }

    /// Missed GIR and holed out in two strokes or fewer from the regulation attempt.
    ///
    /// Regulation is `par - 2` strokes to reach the green. Holing out in two more
    /// strokes means `score <= par`.
    public static func isUpAndDown(_ hole: HoleScore) -> Bool {
        !hole.gir && hole.score <= hole.par
    }

    /// Sand save: at least one sand shot and a score of par or better.
    public static func isSandSave(_ hole: HoleScore) -> Bool {
        hole.sandShots > 0 && hole.score <= hole.par
    }

    /// Aggregate stats for completed rounds.
    ///
    /// Scoring average, score vs par, and putts per round use 18-hole rounds only
    /// so 9-hole scores do not pull those averages down. Percentage and per-hole
    /// averages use every completed hole.
    public static func aggregate(rounds: [Round]) -> AggregateStats {
        let completed = rounds.filter(\.isComplete)
        guard !completed.isEmpty else { return AggregateStats() }

        let eighteen = completed.filter(\.isEighteenHole)
        let holeStats = stats(for: completed.flatMap(\.holes))

        let scoringAverage = StatsMath.average(eighteen.map { Double($0.grossScore) })
        let averageVsPar = StatsMath.average(eighteen.map { Double($0.scoreVsPar) })
        let puttsPerRound = StatsMath.average(eighteen.map { Double($0.totalPutts) })
        let penaltiesPerRound: Double?
        if eighteen.isEmpty {
            penaltiesPerRound = StatsMath.average(completed.map { Double($0.totalPenalties) })
        } else {
            penaltiesPerRound = StatsMath.average(eighteen.map { Double($0.totalPenalties) })
        }

        return AggregateStats(
            roundCount: completed.count,
            eighteenHoleRoundCount: eighteen.count,
            holesPlayed: holeStats.holesPlayed,
            scoringAverage: scoringAverage,
            averageScoreVsPar: averageVsPar,
            fairwayPercentage: holeStats.fairwayPercentage,
            girPercentage: holeStats.girPercentage,
            puttsPerRound: puttsPerRound,
            puttsPerGIR: holeStats.puttsPerGIR,
            threePuttRate: holeStats.threePuttRate,
            upAndDownPercentage: holeStats.upAndDownPercentage,
            sandSavePercentage: holeStats.sandSavePercentage,
            penaltiesPerRound: penaltiesPerRound,
            par3Average: holeStats.par3Average,
            par4Average: holeStats.par4Average,
            par5Average: holeStats.par5Average
        )
    }

    /// Per-round trend points, oldest first. Nine-hole rounds scale score and putts
    /// to an 18-hole equivalent so the chart stays comparable.
    public static func trend(rounds: [Round]) -> [TrendPoint] {
        rounds
            .filter(\.isComplete)
            .sorted { $0.date < $1.date }
            .map { round in
                let roundStats = stats(for: round)
                let scale = round.isEighteenHole ? 1.0 : (18.0 / Double(max(round.holeCount, 1)))
                return TrendPoint(
                    id: round.id,
                    date: round.date,
                    scoringAverage: Double(round.grossScore) * scale,
                    scoreVsPar: Double(round.scoreVsPar) * scale,
                    fairwayPercentage: roundStats.fairwayPercentage,
                    girPercentage: roundStats.girPercentage,
                    putts: Double(round.totalPutts) * scale,
                    puttsPerGIR: roundStats.puttsPerGIR
                )
            }
    }
}
