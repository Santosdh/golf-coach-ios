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
        XCTAssertTrue(app.tabBars.buttons["Practice"].exists)
        XCTAssertTrue(app.tabBars.buttons["Drills"].exists)
        XCTAssertTrue(app.tabBars.buttons["More"].exists)
    }

    func testCanOpenCourseEditor() throws {
        let app = XCUIApplication()
        app.launch()

        app.tabBars.buttons["More"].tap()
        XCTAssertTrue(app.navigationBars["More"].waitForExistence(timeout: 5))
        app.staticTexts["Courses"].tap()
        XCTAssertTrue(app.navigationBars["Courses"].waitForExistence(timeout: 5))
        app.buttons["courses.add"].tap()
        XCTAssertTrue(app.navigationBars["New Course"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["course.name"].exists)
    }
}
