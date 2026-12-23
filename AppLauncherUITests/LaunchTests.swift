import XCTest

@MainActor
final class LaunchTests: XCTestCase {
    func testSearchesAndLaunchesAnApp() {
        let launcher = openLauncher()
        let startsEmpty = !launcher.buttons["result"].exists
        XCTAssertTrue(startsEmpty)

        search(for: "calculator", in: launcher)
        launcher.typeText("\r")

        let calculator = XCUIApplication(bundleIdentifier: "com.apple.calculator")
        let launched = calculator.wait(for: .runningForeground, timeout: 10)
        let closed = launcher.textFields["search"].waitForNonExistence(timeout: 5)
        XCTAssertTrue(launched)
        XCTAssertTrue(closed)
        calculator.terminate()
    }

    func testReturnsFocusToThePreviousApp() {
        let calculator = XCUIApplication(bundleIdentifier: "com.apple.calculator")
        calculator.launch()
        let launcher = openLauncher()
        launcher.typeKey(.escape, modifierFlags: [])
        let closed = launcher.textFields["search"].waitForNonExistence(timeout: 5)
        let returned = calculator.wait(for: .runningForeground, timeout: 5)
        XCTAssertTrue(closed)
        XCTAssertTrue(returned)
        calculator.terminate()
    }

    func testQuitsWithCommandQ() {
        let launcher = openLauncher()
        launcher.typeKey("q", modifierFlags: .command)
        let quit = launcher.wait(for: .notRunning, timeout: 5)
        XCTAssertTrue(quit)
    }

    func testLightAppearance() {
        captureResults(named: "light", requiresLight: "YES")
    }

    func testDarkAppearance() {
        captureResults(named: "dark", requiresLight: "NO")
    }

    private func openLauncher(arguments: [String] = []) -> XCUIApplication {
        let launcher = XCUIApplication()
        launcher.launchArguments = arguments
        launcher.launch()
        let opened = launcher.textFields["search"].waitForExistence(timeout: 5)
        XCTAssertTrue(opened)
        return launcher
    }

    private func search(for query: String, in launcher: XCUIApplication) {
        launcher.typeText(query)
        let found = launcher.buttons["result"].firstMatch.waitForExistence(timeout: 5)
        XCTAssertTrue(found)
    }

    private func captureResults(named name: String, requiresLight: String) {
        let launcher = openLauncher(arguments: ["-NSRequiresAquaSystemAppearance", requiresLight])
        search(for: "cal", in: launcher)
        let screenshot = launcher.dialogs.firstMatch.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
