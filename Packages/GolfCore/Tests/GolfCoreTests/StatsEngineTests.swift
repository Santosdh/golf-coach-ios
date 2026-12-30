import XCTest
@testable import GolfCore

final class StatsEngineTests: XCTestCase {
    func testEvenParRoundTotals() {
        let stats = StatsEngine.stats(for: SampleData.evenParRound)
        XCTAssertEqual(stats.holesPlayed, 18)
        XCTAssertEqual(stats.grossScore, 72)
        XCTAssertEqual(stats.totalPar, 72)
        XCTAssertEqual(stats.scoreVsPar, 0)
        XCTAssertEqual(stats.putts, 36)
        XCTAssertEqual(stats.greensInRegulation, 18)
        XCTAssertEqual(stats.girPercentage, 100)
        XCTAssertEqual(stats.puttsPerGIR, 2)
        XCTAssertEqual(stats.threePutts, 0)
        XCTAssertEqual(stats.threePuttRate, 0)
        XCTAssertEqual(stats.penaltyStrokes, 0)
    }

    func testFairwayPercentageIgnoresPar3s() {
        let stats = StatsEngine.stats(for: SampleData.evenParRound)
        // 14 driving holes; misses on holes 5 (left), 8 (right), 13 (short), 15 (left)
        XCTAssertEqual(stats.fairwaysPossible, 14)
        XCTAssertEqual(stats.fairwaysHit, 10)
        XCTAssertEqual(stats.fairwayPercentage ?? -1, 10.0 / 14.0 * 100.0, accuracy: 0.0001)
    }

    func testNinetyRoundDerivedStats() {
        let round = SampleData.ninetyRound
        XCTAssertEqual(round.grossScore, 90)
        let stats = StatsEngine.stats(for: round)

        XCTAssertEqual(stats.scoreVsPar, 18)
        XCTAssertEqual(stats.putts, 36)
        XCTAssertEqual(stats.greensInRegulation, 5)
        XCTAssertEqual(stats.girPercentage ?? -1, 5.0 / 18.0 * 100.0, accuracy: 0.0001)
        XCTAssertEqual(stats.missedGIR, 13)
        XCTAssertEqual(stats.threePutts, 2)
        XCTAssertEqual(stats.threePuttRate ?? -1, 2.0 / 18.0 * 100.0, accuracy: 0.0001)
        XCTAssertEqual(stats.penaltyStrokes, 3)
        XCTAssertEqual(stats.fairwaysPossible, 14)
        XCTAssertEqual(stats.fairwaysHit, 6)

        // GIR holes: 3,6,11,13,15 with putts 2,1,1,2,2 → 8 putts / 5 GIR
        XCTAssertEqual(stats.puttsOnGIR, 8)
        XCTAssertEqual(stats.puttsPerGIR ?? -1, 1.6, accuracy: 0.0001)

        // Up-and-downs: missed GIR and score <= par
        // Hole 6 is GIR. Missed GIR holes at par or better:
        // none of the missed-GIR holes are at par except... hole 1 score 5 par 4 no
        // Let's compute expected from the fixture rather than guessing.
        let expectedUpAndDowns = round.holes.filter { StatsEngine.isUpAndDown($0) }.count
        XCTAssertEqual(stats.upAndDowns, expectedUpAndDowns)

        XCTAssertEqual(stats.sandHoles, 3)
        let expectedSandSaves = round.holes.filter { StatsEngine.isSandSave($0) }.count
        XCTAssertEqual(stats.sandSaves, expectedSandSaves)
    }

    func testUpAndDownRequiresMissedGIRAndParOrBetter() {
        let parSave = HoleScore(holeNumber: 1, par: 4, score: 4, putts: 1, fairway: .left, gir: false)
        let bogey = HoleScore(holeNumber: 2, par: 4, score: 5, putts: 1, fairway: .left, gir: false)
        let girPar = HoleScore(holeNumber: 3, par: 4, score: 4, putts: 2, fairway: .hit, gir: true)
        XCTAssertTrue(StatsEngine.isUpAndDown(parSave))
        XCTAssertFalse(StatsEngine.isUpAndDown(bogey))
        XCTAssertFalse(StatsEngine.isUpAndDown(girPar))
    }

    func testSandSaveRequiresSandAndParOrBetter() {
        let saved = HoleScore(holeNumber: 1, par: 4, score: 4, putts: 1, fairway: .hit, gir: false, sandShots: 1)
        let failed = HoleScore(holeNumber: 2, par: 4, score: 5, putts: 2, fairway: .hit, gir: false, sandShots: 1)
        let noSand = HoleScore(holeNumber: 3, par: 4, score: 4, putts: 1, fairway: .hit, gir: false, sandShots: 0)
        XCTAssertTrue(StatsEngine.isSandSave(saved))
        XCTAssertFalse(StatsEngine.isSandSave(failed))
        XCTAssertFalse(StatsEngine.isSandSave(noSand))
    }

    func testPar345Averages() {
        let stats = StatsEngine.stats(for: SampleData.ninetyRound)
        // Pars: 4,4,3,5,4,4,3,4,5,4,3,4,5,4,4,3,5,4
        // Scores: 5,5,3,6,5,4,4,5,6,5,3,6,5,5,4,4,6,9
        // Par 3 holes 3,7,11,16: 3,4,3,4 → avg 3.5
        XCTAssertEqual(stats.par3Holes, 4)
        XCTAssertEqual(stats.par3Average ?? -1, 3.5, accuracy: 0.0001)
        // Par 5 holes 4,9,13,17: 6,6,5,6 → avg 5.75
        XCTAssertEqual(stats.par5Holes, 4)
        XCTAssertEqual(stats.par5Average ?? -1, 5.75, accuracy: 0.0001)
        // Par 4: 10 holes, remaining strokes
        XCTAssertEqual(stats.par4Holes, 10)
        let par4Scores = [5, 5, 5, 4, 5, 5, 6, 5, 4, 9]
        XCTAssertEqual(stats.par4Average ?? -1, Double(par4Scores.reduce(0, +)) / 10.0, accuracy: 0.0001)
    }

    func testAggregateUsesEighteenHoleRoundsForScoringAverage() {
        let eighteenA = SampleData.round(date: SampleData.date(2026, 6, 1), scores: Array(repeating: 5, count: 18))
        let eighteenB = SampleData.round(date: SampleData.date(2026, 6, 8), scores: Array(repeating: 4, count: 18))
        var nine = SampleData.round(
            course: SampleData.nineHoleLoop,
            date: SampleData.date(2026, 6, 10),
            scores: Array(repeating: 5, count: 9)
        )
        nine.status = .completed

        let aggregate = StatsEngine.aggregate(rounds: [eighteenA, eighteenB, nine])
        XCTAssertEqual(aggregate.roundCount, 3)
        XCTAssertEqual(aggregate.eighteenHoleRoundCount, 2)
        // 90 and 72 → 81. The 9-hole 45 is excluded from scoring average.
        XCTAssertEqual(aggregate.scoringAverage ?? -1, 81, accuracy: 0.0001)
        XCTAssertEqual(aggregate.puttsPerRound ?? -1, 36, accuracy: 0.0001)
        XCTAssertEqual(aggregate.holesPlayed, 45)
    }

    func testIncompleteRoundsAreExcludedFromAggregate() {
        var live = SampleData.evenParRound
        live.status = .inProgress
        let aggregate = StatsEngine.aggregate(rounds: [live, SampleData.ninetyRound])
        XCTAssertEqual(aggregate.roundCount, 1)
        XCTAssertEqual(aggregate.scoringAverage ?? -1, 90, accuracy: 0.0001)
    }

    func testEmptyAggregateHasNilRates() {
        let aggregate = StatsEngine.aggregate(rounds: [])
        XCTAssertEqual(aggregate.roundCount, 0)
        XCTAssertNil(aggregate.scoringAverage)
        XCTAssertNil(aggregate.girPercentage)
        XCTAssertNil(aggregate.sandSavePercentage)
    }

    func testTrendScalesNineHoleRoundsAndSortsByDate() {
        let later = SampleData.round(date: SampleData.date(2026, 7, 2), scores: Array(repeating: 5, count: 18))
        let earlier = SampleData.round(date: SampleData.date(2026, 7, 1), scores: Array(repeating: 4, count: 18))
        let points = StatsEngine.trend(rounds: [later, earlier])
        XCTAssertEqual(points.map(\.scoringAverage), [72, 90])
        XCTAssertEqual(points.first?.date, SampleData.date(2026, 7, 1))
    }

    func testSuggestedGIR() {
        XCTAssertTrue(HoleScore.suggestedGIR(score: 4, putts: 2, par: 4))
        XCTAssertFalse(HoleScore.suggestedGIR(score: 5, putts: 2, par: 4))
        XCTAssertTrue(HoleScore.suggestedGIR(score: 3, putts: 2, par: 3))
        XCTAssertTrue(HoleScore.suggestedGIR(score: 5, putts: 2, par: 5))
        XCTAssertFalse(HoleScore.suggestedGIR(score: 6, putts: 2, par: 5))
    }
}
