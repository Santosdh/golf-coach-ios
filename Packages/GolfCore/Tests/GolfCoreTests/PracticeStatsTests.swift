import XCTest
@testable import GolfCore

final class PracticeStatsTests: XCTestCase {
    func testTimeByFocusSumsMinutes() {
        let sessions = [
            PracticeSession(durationMinutes: 30, location: .range, focus: .driver),
            PracticeSession(durationMinutes: 20, location: .home, focus: .putting),
            PracticeSession(durationMinutes: 15, location: .course, focus: .driver),
        ]
        let totals = PracticeStats.timeByFocus(sessions: sessions)
        XCTAssertEqual(totals.first { $0.focus == .driver }?.minutes, 45)
        XCTAssertEqual(totals.first { $0.focus == .putting }?.minutes, 20)
        XCTAssertNil(totals.first { $0.focus == .wedges })
    }

    func testDrillSuccessRate() {
        let results = [
            DrillResult(drillID: "lag-putting-ladder", sessionID: UUID(), date: Date(), makes: 8, attempts: 9, hitSuccessMetric: true),
            DrillResult(drillID: "lag-putting-ladder", sessionID: UUID(), date: Date(), makes: 6, attempts: 9, hitSuccessMetric: false),
        ]
        XCTAssertEqual(PracticeStats.successRate(results: results, drillID: "lag-putting-ladder") ?? 0, 14.0 / 18.0, accuracy: 0.0001)
    }
}
