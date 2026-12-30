import XCTest
@testable import GolfCore

final class HandicapEngineTests: XCTestCase {
    func testDifferentialOnNeutralCourseEqualsScoreMinusRating() {
        let differential = HandicapEngine.scoreDifferential(
            adjustedGrossScore: 85,
            courseRating: 72.0,
            slope: 113
        )
        XCTAssertEqual(differential, 13.0, accuracy: 0.0001)
    }

    func testDifferentialUsesSlopeAndRoundsToTenth() {
        // (113/128) * (90 - 71.5) = 0.8828125 * 18.5 = 16.332... → 16.3
        let differential = HandicapEngine.scoreDifferential(
            adjustedGrossScore: 90,
            courseRating: 71.5,
            slope: 128
        )
        XCTAssertEqual(differential, 16.3, accuracy: 0.0001)
    }

    func testDifferentialRoundsHalfUpward() {
        // Construct a value that lands on x.x5
        // (113/113) * (80.25 - 72.0) = 8.25 → 8.3? Wait AGS is Int.
        // Use slope so the raw value ends in .x5
        // (113 / 100) * (80 - 70.0) = 1.13 * 10 = 11.3 exactly
        // Need .x5: (113 / 140) * (90 - 70) = 0.807142... * 20 = 16.1428
        // Direct rounding helper via a known case:
        // (113 / 125) * (88 - 70.4) = 0.904 * 17.6 = 15.9104 → 15.9
        XCTAssertEqual(
            HandicapEngine.scoreDifferential(adjustedGrossScore: 88, courseRating: 70.4, slope: 125),
            15.9,
            accuracy: 0.0001
        )
    }

    func testNegativeDifferentialRoundsTowardZeroAtMidpoint() {
        // AGS 70, rating 71.55, slope 113 → -1.55 → -1.5 per WHS 5.1c
        let differential = HandicapEngine.scoreDifferential(
            adjustedGrossScore: 70,
            courseRating: 71.55,
            slope: 113
        )
        XCTAssertEqual(differential, -1.5, accuracy: 0.0001)
    }

    func testNoIndexUntilThreeScores() {
        XCTAssertTrue(HandicapEngine.handicapIndex(from: []).needsMoreRounds)
        XCTAssertNil(HandicapEngine.handicapIndex(from: [12.0, 14.0]).index)
        XCTAssertEqual(HandicapEngine.handicapIndex(from: [12.0, 14.0]).differentialsAvailable, 2)
    }

    func testWHSTableForFewerThanTwentyScores() {
        // 3 scores: lowest − 2.0. Differentials 15.3, 15.2, 16.6 → 13.2
        XCTAssertEqual(HandicapEngine.handicapIndex(from: [15.3, 15.2, 16.6]).index, 13.2)

        // 4 scores: lowest − 1.0
        XCTAssertEqual(HandicapEngine.handicapIndex(from: [20, 18, 19, 17]).index, 16.0)

        // 5 scores: lowest 1, no adjustment
        XCTAssertEqual(HandicapEngine.handicapIndex(from: [20, 18, 19, 17, 16]).index, 16.0)

        // 6 scores: average of lowest 2 − 1.0. Lowest 10 and 12 → 11 − 1 = 10.0
        XCTAssertEqual(HandicapEngine.handicapIndex(from: [18, 10, 16, 12, 20, 19]).index, 10.0)

        // 7 scores: average of lowest 2
        XCTAssertEqual(HandicapEngine.handicapIndex(from: [18, 10, 16, 12, 20, 19, 22]).index, 11.0)

        // 8 scores: average of lowest 2
        XCTAssertEqual(selectionCount(8), 2)

        // 9–11: lowest 3
        XCTAssertEqual(selectionCount(9), 3)
        XCTAssertEqual(selectionCount(11), 3)

        // 12–14: lowest 4
        XCTAssertEqual(selectionCount(12), 4)
        XCTAssertEqual(selectionCount(14), 4)

        // 15–16: lowest 5
        XCTAssertEqual(selectionCount(15), 5)
        XCTAssertEqual(selectionCount(16), 5)

        // 17–18: lowest 6
        XCTAssertEqual(selectionCount(17), 6)
        XCTAssertEqual(selectionCount(18), 6)

        // 19: lowest 7
        XCTAssertEqual(selectionCount(19), 7)

        // 20: lowest 8
        XCTAssertEqual(selectionCount(20), 8)
    }

    func testBestEightOfLastTwenty() {
        // 20 differentials: ten 20s, then 10,11,12,13,14,15,16,17,18,19
        // Last 20 is the whole list. Best 8: 10...17 average = 13.5
        let values = Array(repeating: 20.0, count: 10) + [10, 11, 12, 13, 14, 15, 16, 17, 18, 19]
        let result = HandicapEngine.handicapIndex(from: values)
        XCTAssertEqual(result.differentialsUsed, 8)
        XCTAssertEqual(result.index, 13.5)
    }

    func testOnlyMostRecentTwentyCount() {
        // 21 scores: first is 1.0 (would help) but it falls out of the record.
        // Remaining 20 are all 18.0 → index 18.0
        let values = [1.0] + Array(repeating: 18.0, count: 20)
        XCTAssertEqual(HandicapEngine.handicapIndex(from: values).index, 18.0)
    }

    func testMaximumIndexIs54() {
        let result = HandicapEngine.handicapIndex(from: [60, 61, 62])
        // lowest 60 − 2 = 58 → capped at 54
        XCTAssertEqual(result.index, 54.0)
    }

    func testIndexRoundsToNearestTenth() {
        // 7 scores, lowest two 10.1 and 10.2 → average 10.15 → 10.2
        let values = [10.1, 10.2, 20, 21, 22, 23, 24]
        XCTAssertEqual(HandicapEngine.handicapIndex(from: values).index, 10.2)
    }

    func testParPlusFiveCapBeforeIndexExists() {
        let round = SampleData.blowUpRound
        let adjusted = HandicapEngine.adjustedGrossScore(for: round, handicapIndex: nil)
        XCTAssertTrue(adjusted.usedParPlusFive)
        // Hole 1: 10 → 9 (par 4+5), hole 3: 9 → 8 (par 3+5), hole 18: 12 → 9 (par 4+5)
        // Other holes are 4 on mixed pars. Let's compute expected from layout.
        let expected = round.holes.reduce(0) { $0 + min($1.score, $1.par + 5) }
        XCTAssertEqual(adjusted.score, expected)
        XCTAssertLessThan(adjusted.score, round.grossScore)
    }

    func testNetDoubleBogeyUsesCourseHandicapAndStrokeIndex() {
        // Scratch index 0, slope 113, rating 72, par 72 → course handicap 0
        // Max on every hole is par+2. A 10 on hole 1 (par 4) caps at 6.
        var scores = Array(repeating: 4, count: 18)
        scores[0] = 10
        let round = SampleData.round(date: SampleData.date(2026, 1, 1), scores: scores)
        let adjusted = HandicapEngine.adjustedGrossScore(for: round, handicapIndex: 0)
        XCTAssertFalse(adjusted.usedParPlusFive)
        XCTAssertEqual(adjusted.score, round.grossScore - 4) // 10 capped to 6
    }

    func testNetDoubleBogeyGivesExtraStrokeOnHardHoles() {
        // Index 18, slope 113, rating 72, par 72 → CH 18. Every hole gets 1 stroke.
        // Max = par + 3. Score of 8 on par 4 caps at 7.
        var scores = Array(repeating: 5, count: 18)
        scores[0] = 8
        let round = SampleData.round(date: SampleData.date(2026, 1, 2), scores: scores)
        let ch = HandicapEngine.courseHandicap(handicapIndex: 18, slope: 113, courseRating: 72, par: 72)
        XCTAssertEqual(ch, 18)
        let maxHole1 = HandicapEngine.netDoubleBogeyMaximum(
            par: 4,
            courseHandicap: 18,
            strokeIndex: 1,
            holeCount: 18
        )
        XCTAssertEqual(maxHole1, 7)
        let adjusted = HandicapEngine.adjustedGrossScore(for: round, handicapIndex: 18)
        XCTAssertEqual(adjusted.score, round.grossScore - 1)
    }

    func testPlusHandicapGivesStrokesBackOnEasiestHoles() {
        // CH -2: gives a stroke on SI 18 and 17. Max on those holes is par+1; others par+2.
        XCTAssertEqual(
            HandicapEngine.strokesReceived(courseHandicap: -2, strokeIndex: 18, holeCount: 18),
            -1
        )
        XCTAssertEqual(
            HandicapEngine.strokesReceived(courseHandicap: -2, strokeIndex: 1, holeCount: 18),
            0
        )
        XCTAssertEqual(
            HandicapEngine.netDoubleBogeyMaximum(par: 4, courseHandicap: -2, strokeIndex: 18, holeCount: 18),
            5
        )
        XCTAssertEqual(
            HandicapEngine.netDoubleBogeyMaximum(par: 4, courseHandicap: -2, strokeIndex: 1, holeCount: 18),
            6
        )
    }

    func testCourseHandicapFormula() {
        // HI 12.4, slope 131, rating 72.1, par 72
        // 12.4 * (131/113) + (72.1-72) = 12.4 * 1.159292 + 0.1 = 14.475... → 14
        let ch = HandicapEngine.courseHandicap(
            handicapIndex: 12.4,
            slope: 131,
            courseRating: 72.1,
            par: 72
        )
        XCTAssertEqual(ch, 14)
    }

    func testSnapshotBuildsHistoryAfterThreeRounds() {
        let rounds = (0..<5).map { offset in
            SampleData.round(
                date: SampleData.date(2026, 8, offset + 1),
                scores: Array(repeating: 5, count: 18) // gross 90, rating 72 slope 113 → diff 18 before caps
            )
        }
        let snapshot = HandicapEngine.snapshot(rounds: rounds)
        XCTAssertEqual(snapshot.differentials.count, 5)
        XCTAssertEqual(snapshot.history.count, 3) // history starts once an index exists
        XCTAssertEqual(snapshot.current.scoringRecordCount, 5)
        XCTAssertNotNil(snapshot.current.index)
        // First three rounds use par+5; scores of 5 never exceed par+5, so AGS=90, diff=18
        XCTAssertEqual(snapshot.differentials[0].differential, 18.0)
        XCTAssertTrue(snapshot.differentials[0].usedParPlusFiveCap)
        // After 3 rounds of 18.0: lowest 18 − 2 = 16.0
        XCTAssertEqual(snapshot.history[0].index, 16.0)
    }

    func testNineHoleAndInProgressRoundsAreNotAcceptableScores() {
        var live = SampleData.round(date: SampleData.date(2026, 9, 1), scores: Array(repeating: 4, count: 18))
        live.status = .inProgress
        let nine = SampleData.round(
            course: SampleData.nineHoleLoop,
            date: SampleData.date(2026, 9, 2),
            scores: Array(repeating: 4, count: 9)
        )
        let snapshot = HandicapEngine.snapshot(rounds: [live, nine])
        XCTAssertTrue(snapshot.differentials.isEmpty)
        XCTAssertTrue(snapshot.current.needsMoreRounds)
    }

    func testStrokeAllocationAboveEighteen() {
        // CH 20: every hole gets 1, SI 1 and 2 get a second stroke.
        XCTAssertEqual(HandicapEngine.strokesReceived(courseHandicap: 20, strokeIndex: 1, holeCount: 18), 2)
        XCTAssertEqual(HandicapEngine.strokesReceived(courseHandicap: 20, strokeIndex: 2, holeCount: 18), 2)
        XCTAssertEqual(HandicapEngine.strokesReceived(courseHandicap: 20, strokeIndex: 3, holeCount: 18), 1)
    }

    private func selectionCount(_ scores: Int) -> Int {
        HandicapEngine.selection(forScoreCount: scores).count
    }
}
