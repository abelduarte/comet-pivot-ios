import XCTest

final class CometPivotUITests: XCTestCase {
    func testMainMenuShowsPrimaryActions() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["Play"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Leaderboard"].exists)
        XCTAssertTrue(app.buttons["Settings"].exists)
    }
}
