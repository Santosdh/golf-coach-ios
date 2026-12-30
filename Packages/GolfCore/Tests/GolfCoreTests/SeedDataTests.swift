import XCTest
@testable import GolfCore

final class SeedDataTests: XCTestCase {
    func testLoadsSevenTypicalBands() throws {
        let table = try SeedData.loadBenchmarks()
        XCTAssertEqual(table.label, "typical")
        XCTAssertEqual(table.defaultBand, 15)
        XCTAssertEqual(table.benchmarks.map(\.band), [0, 5, 10, 15, 20, 25, 30])

        let fifteen = try XCTUnwrap(table.band(15))
        XCTAssertEqual(fifteen.girPct, 28)
        XCTAssertEqual(fifteen.fairwaysPct, 46)
        XCTAssertEqual(fifteen.puttsPerRound, 32.5)
        XCTAssertEqual(fifteen.threePuttRate, 9)
        XCTAssertEqual(fifteen.upAndDownPct, 27)
    }

    func testLoadsTwentyCoachDrillsIncludingFaults() throws {
        let library = try SeedData.loadDrills()
        XCTAssertEqual(library.drills.count, 20)
        XCTAssertEqual(library.faultDrills.count, 6)
        XCTAssertEqual(library.drills(for: .fairwaysPct).count, 2)
        XCTAssertEqual(library.drills(for: .upAndDownPct).count, 3)
        XCTAssertNotNil(library.drill(id: "lag-putting-ladder"))
        XCTAssertTrue(library.drills.contains { $0.target == "fault:early extension" })
    }

    func testSuccessMetricParser() {
        let gate = SuccessMetric.parse("7/10 balls start through the gate")
        XCTAssertEqual(gate.requiredMakes, 7)
        XCTAssertEqual(gate.requiredAttempts, 10)
        XCTAssertTrue(gate.isHit(makes: 7, attempts: 10))
        XCTAssertFalse(gate.isHit(makes: 6, attempts: 10))

        let around = SuccessMetric.parse("Hole all 6 in a row")
        XCTAssertEqual(around.requiredMakes, 6)
        XCTAssertEqual(around.requiredAttempts, 6)
        XCTAssertTrue(around.isParseable)

        let spaced = SuccessMetric.parse("7 / 10 balls start through the gate")
        XCTAssertEqual(spaced.requiredMakes, 7)
        XCTAssertEqual(spaced.requiredAttempts, 10)
    }
}
