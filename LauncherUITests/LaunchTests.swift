import XCTest

final class LaunchTests: XCTestCase {
    @MainActor
    func testLaunch() {
        let app = XCUIApplication()
        app.launch()
        let visible = app.staticTexts["Hello, Launcher!"].waitForExistence(timeout: 5)
        XCTAssertTrue(visible)
    }
}
