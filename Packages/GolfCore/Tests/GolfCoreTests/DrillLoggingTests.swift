import XCTest
@testable import GolfCore

final class DrillLoggingTests: XCTestCase {
    func testDecodesOptionalCoachingFieldsWhenPresent() throws {
        let json = """
        {
          "name": "Sample Drill",
          "category": "putting",
          "target": "threePuttRate",
          "setup": ["Place balls"],
          "success": "8/9 finish inside 3 ft",
          "difficulty": 2,
          "reps": "9 putts",
          "why": "Builds distance control.",
          "keyFeels": ["Smooth tempo"],
          "commonMistakes": ["Decelerating"],
          "easier": "Start at 15 feet.",
          "harder": "Add a 50-foot station.",
          "demoSearch": "lag putting ladder drill"
        }
        """.data(using: .utf8)!

        let drill = try JSONDecoder().decode(Drill.self, from: json)
        XCTAssertEqual(drill.why, "Builds distance control.")
        XCTAssertEqual(drill.keyFeels, ["Smooth tempo"])
        XCTAssertEqual(drill.commonMistakes, ["Decelerating"])
        XCTAssertEqual(drill.easier, "Start at 15 feet.")
        XCTAssertEqual(drill.harder, "Add a 50-foot station.")
        XCTAssertEqual(drill.demoSearch, "lag putting ladder drill")
        XCTAssertEqual(
            drill.demoURL?.absoluteString,
            "https://www.youtube.com/results?search_query=lag%20putting%20ladder%20drill"
        )
    }

    func testLoadsCoachContentConfirmationAndAnimationForAllDrills() throws {
        let library = try SeedData.loadDrills()
        XCTAssertEqual(library.drills.count, 20)
        for drill in library.drills {
            XCTAssertFalse(drill.why.isEmpty, drill.name)
            XCTAssertFalse(drill.keyFeels.isEmpty, drill.name)
            XCTAssertFalse(drill.commonMistakes.isEmpty, drill.name)
            XCTAssertFalse(drill.easier.isEmpty, drill.name)
            XCTAssertFalse(drill.harder.isEmpty, drill.name)
            XCTAssertFalse(drill.demoSearch.isEmpty, drill.name)
            XCTAssertGreaterThanOrEqual(drill.confirmation.count, 3, drill.name)
            XCTAssertLessThanOrEqual(drill.confirmation.count, 4, drill.name)
            let animation = try XCTUnwrap(drill.animation, drill.name)
            XCTAssertFalse(animation.caption.isEmpty, drill.name)
            XCTAssertEqual(drill.resolvedAnimation.scene, animation.scene)
        }

        let towel = try XCTUnwrap(library.drill(id: "ball-first-towel-drill"))
        XCTAssertEqual(towel.animation?.scene, .lowPoint)
        XCTAssertEqual(towel.confirmation.first, "Divot starts at or ahead of the ball position")

        let lag = try XCTUnwrap(library.drill(id: "lag-putting-ladder"))
        XCTAssertEqual(lag.animation?.scene, .puttLag)
        XCTAssertEqual(lag.why.contains("3-putts"), true)
    }

    func testEveryDrillHasCoachConfirmationAndMappedSceneVariant() throws {
        let expected: [String: (DrillSceneType, String)] = [
            "Gate Start-Line Drill": (.startLine, "gate"),
            "Fairway Corridor Challenge": (.startLine, "corridor"),
            "75% Tee Shot Control": (.tempo, "balance"),
            "Alignment Stick Station": (.alignment, "railroad"),
            "Ball-First Towel Drill": (.lowPoint, "towel"),
            "Approach Random Targets": (.startLine, "targets"),
            "Wedge Distance Ladder": (.landingSpot, "clock"),
            "Chipping Landing Spot": (.landingSpot, "towel"),
            "Up-and-Down Challenge": (.landingSpot, "nineBalls"),
            "One-Club Bump-and-Run": (.landingSpot, "bump"),
            "Bunker Line Drill": (.bunkerEntry, "line"),
            "Lag Putting Ladder": (.puttLag, "ladder"),
            "Around-the-World 4-Footers": (.puttLag, "circle"),
            "6-Foot Make Test": (.puttLag, "breaker"),
            "Putting Gate Stroke": (.startLine, "puttGate"),
            "Headcover Outside Ball": (.swingPath, "headcover"),
            "Pump Drill (Lag)": (.swingPath, "lag"),
            "Chair Behind Hips": (.alignment, "posture"),
            "Towel Under Arms": (.swingPath, "connection"),
            "Metronome Tempo 3:1": (.tempo, "beats"),
        ]

        let library = try SeedData.loadDrills()
        XCTAssertEqual(Set(library.drills.map(\.name)), Set(expected.keys))
        for drill in library.drills {
            let mapping = try XCTUnwrap(expected[drill.name], drill.name)
            let animation = try XCTUnwrap(drill.animation, drill.name)
            XCTAssertEqual(animation.scene, mapping.0, drill.name)
            XCTAssertEqual(animation.variant, mapping.1, drill.name)
            XCTAssertFalse(animation.caption.isEmpty, drill.name)
            XCTAssertGreaterThanOrEqual(drill.confirmation.count, 3, drill.name)
        }
    }

    func testSceneMapperFallsBackByCategoryAndName() {
        let unnamed = Drill(
            name: "Range Session",
            category: "driver",
            target: "fairwaysPct",
            setup: [],
            success: "7/10",
            difficulty: 1,
            reps: "10"
        )
        XCTAssertEqual(DrillSceneMapper.fallbackScene(for: unnamed), .startLine)

        let bunker = Drill(
            name: "Bunker practice",
            category: "wedges",
            target: "sandSavePct",
            setup: [],
            success: "7/10",
            difficulty: 2,
            reps: "10"
        )
        XCTAssertEqual(DrillSceneMapper.fallbackScene(for: bunker), .bunkerEntry)
    }

    func testSuccessMetricPrefillUsesParsedAttempts() throws {
        let library = try SeedData.loadDrills()
        let gate = try XCTUnwrap(library.drill(id: "gate-start-line-drill"))
        let prefill = DrillSessionLogger.prefilledScore(for: gate)
        XCTAssertEqual(prefill.makes, 0)
        XCTAssertEqual(prefill.attempts, 10)

        let around = try XCTUnwrap(library.drill(id: "around-the-world-4-footers"))
        XCTAssertEqual(DrillSessionLogger.prefilledScore(for: around).attempts, 6)
    }

    func testUnparseableSuccessMetricIsMarkedAndFallsBack() {
        let metric = SuccessMetric.parse("Leave every ball inside a club length")
        XCTAssertFalse(metric.isParseable)
        let drill = Drill(
            name: "Custom",
            category: "putting",
            target: "puttsPerRound",
            setup: [],
            success: "Leave every ball inside a club length",
            difficulty: 1,
            reps: "10"
        )
        XCTAssertEqual(DrillSessionLogger.prefilledScore(for: drill).attempts, 10)
    }

    func testLoggingFromDetailCreatesSessionAndResult() throws {
        let library = try SeedData.loadDrills()
        let drill = try XCTUnwrap(library.drill(id: "chipping-landing-spot"))
        let previous = [
            PracticeSession(date: Date(timeIntervalSince1970: 10), durationMinutes: 20, location: .home, focus: .putting),
            PracticeSession(date: Date(timeIntervalSince1970: 20), durationMinutes: 30, location: .course, focus: .chipping),
        ]
        let location = DrillSessionLogger.lastUsedLocation(from: previous)
        XCTAssertEqual(location, .course)

        let entry = DrillSessionLogger.log(
            drill: drill,
            makes: 7,
            attempts: 10,
            notes: "Landed it well",
            location: location,
            durationMinutes: 18,
            date: Date(timeIntervalSince1970: 30)
        )

        XCTAssertEqual(entry.session.focus, .chipping)
        XCTAssertEqual(entry.session.location, .course)
        XCTAssertEqual(entry.session.drillID, drill.id)
        XCTAssertEqual(entry.session.repsMade, 7)
        XCTAssertEqual(entry.session.repsAttempted, 10)
        XCTAssertEqual(entry.session.durationMinutes, 18)
        XCTAssertEqual(entry.result.drillID, drill.id)
        XCTAssertEqual(entry.result.sessionID, entry.session.id)
        XCTAssertTrue(entry.result.hitSuccessMetric)
        XCTAssertEqual(PracticeStats.successRate(results: [entry.result], drillID: drill.id) ?? 0, 0.7, accuracy: 0.0001)
    }

    func testCategoryMapsToPracticeFocus() {
        XCTAssertEqual(DrillSessionLogger.focus(forCategory: "driver"), .driver)
        XCTAssertEqual(DrillSessionLogger.focus(forCategory: "swing change"), .swingChange)
        XCTAssertEqual(DrillSessionLogger.focus(forCategory: "wedges"), .wedges)
    }

    func testYouTubeSearchEncodesSpacesAndPunctuation() {
        let url = Drill.youtubeSearchURL(for: "gate start-line drill")
        XCTAssertEqual(url?.absoluteString, "https://www.youtube.com/results?search_query=gate%20start-line%20drill")
        XCTAssertNil(Drill.youtubeSearchURL(for: "   "))
    }
}
