import XCTest
@testable import GolfCore

final class GapEngineTests: XCTestCase {
    func testIgnoresStatsThatBeatTheTargetBand() throws {
        let table = try SeedData.loadBenchmarks()
        let target = try XCTUnwrap(table.band(15))
        let better = try XCTUnwrap(table.nextBetterBand(than: 15))
        let player = AggregateStats(
            scoringAverage: 84,
            fairwayPercentage: 50,
            girPercentage: 35,
            puttsPerRound: 31,
            threePuttRate: 6,
            upAndDownPercentage: 30,
            sandSavePercentage: 25,
            penaltiesPerRound: 1.0
        )

        let gaps = GapEngine.rankedGaps(player: player, target: target, better: better)
        XCTAssertTrue(gaps.isEmpty)
    }

    func testRanksByNormalizedDistanceFromNextBetterBand() throws {
        let table = try SeedData.loadBenchmarks()
        let target = try XCTUnwrap(table.band(15))
        let better = try XCTUnwrap(table.band(10))

        // Target 15 typical GIR 28, band 10 typical 38, spread 10.
        // Player GIR 18 → distance from better band = 20 → normalized 2.0
        // Target 15 typical FIR 46, band 10 typical 50, spread 4.
        // Player FIR 42 → distance from better = 8 → normalized 2.0
        // Make GIR worse so it ranks first: player GIR 8 → distance 30 → normalized 3.0
        let player = AggregateStats(
            scoringAverage: 90,
            fairwayPercentage: 42,
            girPercentage: 8,
            puttsPerRound: 33.0,
            threePuttRate: 10,
            upAndDownPercentage: 26,
            sandSavePercentage: 21,
            penaltiesPerRound: 1.5
        )

        let gaps = GapEngine.rankedGaps(player: player, target: target, better: better)
        XCTAssertFalse(gaps.isEmpty)
        XCTAssertEqual(gaps.first?.stat, .girPct)
        XCTAssertEqual(gaps.first?.normalizedGap ?? 0, 3.0, accuracy: 0.0001)
        XCTAssertEqual(gaps.first?.betterTypical, 38)
        XCTAssertEqual(gaps.first?.bandSpread ?? 0, 10, accuracy: 0.0001)

        let fir = try XCTUnwrap(gaps.first { $0.stat == .fairwaysPct })
        XCTAssertEqual(fir.normalizedGap, 2.0, accuracy: 0.0001)
    }

    func testTopTwoGapsAreTheLargestNormalizedGaps() throws {
        let table = try SeedData.loadBenchmarks()
        let rounds = weakRounds()
        let report = try XCTUnwrap(GapEngine.report(rounds: rounds, table: table, targetBand: 15, window: 10))
        XCTAssertEqual(report.topGaps.count, 2)
        XCTAssertEqual(report.topGaps.map(\.stat), Array(report.rankedGaps.prefix(2).map(\.stat)))
        XCTAssertGreaterThanOrEqual(report.topGaps[0].normalizedGap, report.topGaps[1].normalizedGap)
        XCTAssertEqual(report.windowRoundCount, 2)
        XCTAssertTrue(report.topGaps[0].explanation.contains("typical"))
    }

    func testWindowUsesMostRecentCompletedRounds() throws {
        let table = try SeedData.loadBenchmarks()
        var rounds = weakRounds()
        rounds.append(
            SampleData.round(
                date: SampleData.date(2026, 1, 1),
                scores: Array(repeating: 3, count: 18),
                putts: Array(repeating: 1, count: 18),
                gir: Array(repeating: true, count: 18)
            )
        )
        let report = try XCTUnwrap(GapEngine.report(rounds: rounds, table: table, targetBand: 15, window: 2))
        XCTAssertEqual(report.windowRoundCount, 2)
        XCTAssertGreaterThan(report.playerStats.scoringAverage ?? 0, 80)
    }

    func testScratchUsesSpreadToBandFive() throws {
        let table = try SeedData.loadBenchmarks()
        let scratch = try XCTUnwrap(table.band(0))
        let player = AggregateStats(girPercentage: 40)
        let five = try XCTUnwrap(table.band(5))
        let gaps = GapEngine.rankedGaps(player: player, target: scratch, better: scratch, spreadAnchor: five)
        let gir = try XCTUnwrap(gaps.first { $0.stat == .girPct })
        XCTAssertEqual(gir.distanceFromBetterBand, 25, accuracy: 0.0001)
        // Scratch has no better band, so spread is scratch 65 vs band 5's 50 = 15.
        XCTAssertEqual(gir.bandSpread, 15, accuracy: 0.0001)
        XCTAssertEqual(gir.normalizedGap, 25.0 / 15.0, accuracy: 0.0001)
    }

    private func weakRounds() -> [Round] {
        let scores = Array(repeating: 6, count: 18)
        let putts = Array(repeating: 3, count: 18)
        let gir = Array(repeating: false, count: 18)
        let fairways = Array(repeating: FairwayResult.left, count: 18)
        return [
            SampleData.round(date: SampleData.date(2026, 6, 1), scores: scores, putts: putts, gir: gir, fairways: fairways),
            SampleData.round(date: SampleData.date(2026, 6, 8), scores: scores, putts: putts, gir: gir, fairways: fairways),
        ]
    }
}
