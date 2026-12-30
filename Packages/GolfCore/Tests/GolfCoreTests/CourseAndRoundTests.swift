import XCTest
@testable import GolfCore

final class CourseAndRoundTests: XCTestCase {
    func testCourseParAndHoleLookup() {
        let course = SampleData.pineValley
        XCTAssertEqual(course.holeCount, 18)
        XCTAssertEqual(course.par, 72)
        XCTAssertEqual(course.hole(number: 3)?.par, 3)
        XCTAssertEqual(course.tee(named: "white")?.slope, 124)
        XCTAssertTrue(course.isEighteenHole)
    }

    func testStrokeIndexFallsBackToHoleNumber() {
        var course = SampleData.pineValley
        course.holes[0].strokeIndex = nil
        XCTAssertEqual(course.strokeIndex(forHole: 1), 1)
        XCTAssertEqual(course.strokeIndex(forHole: 2), 2)
    }

    func testValidatorAcceptsSampleCourse() {
        XCTAssertTrue(CourseValidator.isValid(SampleData.pineValley))
        XCTAssertTrue(CourseValidator.isValid(SampleData.nineHoleLoop))
    }

    func testValidatorRejectsBadCourse() {
        let course = Course(
            name: "  ",
            tees: [TeeSet(name: "White", courseRating: 0, slope: 12)],
            holes: [HoleDefinition(number: 1, par: 2)]
        )
        let errors = CourseValidator.validate(course)
        XCTAssertTrue(errors.contains(.emptyName))
        XCTAssertTrue(errors.contains(.invalidHoleCount(1)))
        XCTAssertTrue(errors.contains(.invalidPar(hole: 1, par: 2)))
        XCTAssertTrue(errors.contains(.invalidSlope(tee: "White", slope: 12)))
        XCTAssertTrue(errors.contains(.invalidRating(tee: "White", rating: 0)))
    }

    func testStartingARoundSnapshotsCourseAndTee() {
        let course = SampleData.pineValley
        let tee = course.tees[1]
        let round = Round.start(course: course, tee: tee, date: SampleData.date(2026, 4, 1), conditions: "Windy")
        XCTAssertEqual(round.courseName, "Pine Valley Municipal")
        XCTAssertEqual(round.teeName, "Blue")
        XCTAssertEqual(round.courseRating, 72.1)
        XCTAssertEqual(round.slope, 131)
        XCTAssertEqual(round.holes.count, 18)
        XCTAssertEqual(round.holes[2].fairway, .notApplicable)
        XCTAssertEqual(round.status, .inProgress)
        XCTAssertTrue(round.shots.isEmpty)
        XCTAssertEqual(round.conditions, "Windy")
    }

    func testGrossScoreAndPuttsAreDerived() {
        let round = SampleData.ninetyRound
        XCTAssertEqual(round.grossScore, 90)
        XCTAssertEqual(round.totalPutts, 36)
        XCTAssertEqual(round.totalPenalties, 3)
        XCTAssertEqual(round.scoreVsPar, 18)
        XCTAssertTrue(round.isComplete)
    }

    func testShotPlaceholderCanAttachWithoutChangingHoleScores() {
        var round = SampleData.evenParRound
        round.shots = [
            Shot(roundID: round.id, holeNumber: 1, sequence: 1, source: .launchMonitor, club: "Driver", carryYards: 240),
        ]
        XCTAssertEqual(round.shots.count, 1)
        XCTAssertEqual(round.grossScore, 72)
        XCTAssertEqual(StatsEngine.stats(for: round).grossScore, 72)
    }
}
