import XCTest
@testable import GolfCore

final class RecommendationEngineTests: XCTestCase {
    func testRecommendsTwoLowestDifficultyDrillsForAGap() throws {
        let library = try SeedData.loadDrills()
        let drills = RecommendationEngine.recommendedDrills(for: .upAndDownPct, library: library, results: [])
        XCTAssertEqual(drills.count, 2)
        XCTAssertEqual(drills.map(\.drill.difficulty), [1, 1])
        XCTAssertEqual(Set(drills.map(\.drill.name)), ["Chipping Landing Spot", "One-Club Bump-and-Run"])
    }

    func testFairwayGapStartsAtDifficultyTwoBecauseNoEasierDrillExists() throws {
        let library = try SeedData.loadDrills()
        let drills = RecommendationEngine.recommendedDrills(for: .fairwaysPct, library: library, results: [])
        XCTAssertEqual(drills.count, 2)
        XCTAssertEqual(drills.map(\.drill.difficulty), [2, 2])
    }

    func testGIRGapStartsWithDifficultyOneThenTwo() throws {
        let library = try SeedData.loadDrills()
        let drills = RecommendationEngine.recommendedDrills(for: .girPct, library: library, results: [])
        XCTAssertEqual(drills.map(\.drill.difficulty), [1, 2])
        XCTAssertEqual(drills.first?.drill.name, "Alignment Stick Station")
    }

    func testPromotesAfterThreeSuccessfulSessionsAtCurrentDifficulty() throws {
        let library = try SeedData.loadDrills()
        let landing = try XCTUnwrap(library.drill(id: "chipping-landing-spot"))
        let results = (0..<3).map { offset in
            RecommendationEngine.makeResult(
                drill: landing,
                sessionID: UUID(),
                date: Date(timeIntervalSince1970: Double(offset)),
                makes: 7,
                attempts: 10
            )
        }

        let drills = RecommendationEngine.recommendedDrills(for: .upAndDownPct, library: library, results: results)
        XCTAssertEqual(drills.count, 2)
        XCTAssertEqual(drills.first?.recommendedDifficulty, 3)
        XCTAssertEqual(drills.first?.drill.name, "Up-and-Down Challenge")
        XCTAssertEqual(drills.first?.drill.difficulty, 3)
    }

    func testDoesNotPromoteAfterTwoSuccessfulSessions() throws {
        let library = try SeedData.loadDrills()
        let landing = try XCTUnwrap(library.drill(id: "chipping-landing-spot"))
        let results = (0..<2).map { offset in
            RecommendationEngine.makeResult(
                drill: landing,
                sessionID: UUID(),
                date: Date(timeIntervalSince1970: Double(offset)),
                makes: 8,
                attempts: 10
            )
        }
        let drills = RecommendationEngine.recommendedDrills(for: .upAndDownPct, library: library, results: results)
        XCTAssertEqual(drills.first?.recommendedDifficulty, 1)
    }

    func testFailedSessionsDoNotCountTowardPromotion() throws {
        let library = try SeedData.loadDrills()
        let landing = try XCTUnwrap(library.drill(id: "chipping-landing-spot"))
        let results = (0..<3).map { offset in
            RecommendationEngine.makeResult(
                drill: landing,
                sessionID: UUID(),
                date: Date(timeIntervalSince1970: Double(offset)),
                makes: 4,
                attempts: 10
            )
        }
        XCTAssertTrue(results.allSatisfy { !$0.hitSuccessMetric })
        let drills = RecommendationEngine.recommendedDrills(for: .upAndDownPct, library: library, results: results)
        XCTAssertEqual(drills.first?.recommendedDifficulty, 1)
    }

    func testFaultDrillsAreNotRecommendedForStatGaps() throws {
        let library = try SeedData.loadDrills()
        let gap = StatGap(
            stat: .girPct,
            playerValue: 10,
            targetTypical: 28,
            betterTypical: 38,
            bandSpread: 10,
            distanceFromBetterBand: 28,
            normalizedGap: 2.8,
            explanation: "test"
        )
        let recs = RecommendationEngine.recommendations(for: [gap], library: library, results: [])
        XCTAssertEqual(recs.count, 1)
        XCTAssertTrue(recs[0].drills.allSatisfy { !$0.drill.isFaultDrill })
        XCTAssertEqual(library.faultDrills.count, 6)
    }

    func testRecommendationsFollowTopGaps() throws {
        let library = try SeedData.loadDrills()
        let gaps = [
            StatGap(stat: .threePuttRate, playerValue: 20, targetTypical: 9, betterTypical: 7, bandSpread: 2, distanceFromBetterBand: 13, normalizedGap: 6.5, explanation: "putts"),
            StatGap(stat: .fairwaysPct, playerValue: 30, targetTypical: 46, betterTypical: 50, bandSpread: 4, distanceFromBetterBand: 20, normalizedGap: 5, explanation: "fir"),
        ]
        let recs = RecommendationEngine.recommendations(for: gaps, library: library, results: [])
        XCTAssertEqual(recs.map(\.gap.stat), [.threePuttRate, .fairwaysPct])
        XCTAssertEqual(recs[0].drills.first?.drill.name, "Lag Putting Ladder")
        XCTAssertEqual(recs[0].drills.count, 2)
        XCTAssertEqual(recs[1].drills.count, 2)
    }
}
