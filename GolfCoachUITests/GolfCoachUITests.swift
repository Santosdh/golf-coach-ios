import XCTest

final class GolfCoachUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLaunchShowsPrimaryTabs() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Rounds"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Stats"].exists)
        XCTAssertTrue(app.tabBars.buttons["Handicap"].exists)
        XCTAssertTrue(app.tabBars.buttons["Courses"].exists)
    }

    func testCanOpenCourseEditor() throws {
        let app = XCUIApplication()
        app.launch()

        app.tabBars.buttons["Courses"].tap()
        XCTAssertTrue(app.navigationBars["Courses"].waitForExistence(timeout: 5))
        app.buttons["courses.add"].tap()
        XCTAssertTrue(app.navigationBars["New Course"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["course.name"].exists)
    }
}
