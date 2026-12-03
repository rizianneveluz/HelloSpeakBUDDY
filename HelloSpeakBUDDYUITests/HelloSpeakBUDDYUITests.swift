import XCTest
import XCUIAutomation

@MainActor
final class WelcomeScreenUITests: XCTestCase {
    private func makeApplication() throws -> XCUIApplication {
        let identifier = try XCTUnwrap(
            Bundle(for: Self.self).object(forInfoDictionaryKey: "AppUnderTestBundleIdentifier") as? String
        )
        return XCUIApplication(bundleIdentifier: identifier)
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    override func tearDownWithError() throws {
        XCUIDevice.shared.orientation = .portrait
    }

    func testBothButtonsPresentAndDismissJapaneseAlert() throws {
        let app = try makeApplication()
        app.launch()

        for label in ["閉じる", "プランに登録する"] {
            let button = app.buttons[label]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            XCTAssertTrue(button.isHittable)
            button.tap()

            let alert = app.alerts.firstMatch
            XCTAssertTrue(alert.waitForExistence(timeout: 3))
            XCTAssertTrue(alert.staticTexts["この機能は現在ご利用いただけません"].exists)
            XCTAssertTrue(alert.staticTexts["今後のアップデートをお楽しみに！"].exists)
            alert.buttons["OK"].tap()
            XCTAssertTrue(alert.waitForNonExistence(timeout: 3))
        }
    }

    func testRefreshIsLeftOfCloseAndKeepsControlsAvailable() throws {
        let app = try makeApplication()
        app.launch()

        let refresh = app.buttons["アニメーションを再生"]
        let close = app.buttons["閉じる"]
        let register = app.buttons["プランに登録する"]
        XCTAssertTrue(refresh.waitForExistence(timeout: 5))
        XCTAssertLessThan(refresh.frame.midX, close.frame.midX)
        refresh.tap()
        refresh.tap()

        XCTAssertTrue(refresh.isHittable)
        XCTAssertTrue(close.isHittable)
        XCTAssertTrue(register.isHittable)
        XCTAssertEqual(app.alerts.count, 0)
    }

    func testRefreshResetsAndReplaysRenderedBars() throws {
        let app = try makeApplication()
        app.launch()
        let graph = app.otherElements["growthGraph"]
        XCTAssertTrue(graph.waitForExistence(timeout: 5))

        // Measure the actual blue bar pixels, rather than an animation state flag.
        let fullArea = try waitForFullBars(graph)
        let refresh = app.buttons["アニメーションを再生"]
        refresh.tap()
        let resetArea = try bluePixelCount(in: graph)
        XCTAssertLessThan(Double(resetArea), Double(fullArea) * 0.1)
        try waitForBarArea(in: graph, minimum: Double(fullArea) * 0.95)

        refresh.tap()
        let growing = try waitForGrowingBars(in: graph, fullArea: fullArea)
        XCTAssertTrue(growing, "Expected visible bar growth before refreshing again")
        refresh.tap()
        let secondResetArea = try bluePixelCount(in: graph)
        XCTAssertLessThan(Double(secondResetArea), Double(fullArea) * 0.1)
        try waitForBarArea(in: graph, minimum: Double(fullArea) * 0.95)
    }

    private func waitForGrowingBars(in graph: XCUIElement, fullArea: Int) throws -> Bool {
        let deadline = Date().addingTimeInterval(4)
        while Date() < deadline {
            let fraction = Double(try bluePixelCount(in: graph)) / Double(fullArea)
            if fraction > 0.1 && fraction < 0.9 { return true }
            Thread.sleep(forTimeInterval: 0.05)
        }
        return false
    }

    private func waitForFullBars(_ graph: XCUIElement) throws -> Int {
        // Completion is one second after the initial 800 ms delay. Allow
        // additional time for simulator scheduling without requiring exact timing.
        let deadline = Date().addingTimeInterval(6)
        var previous = 0
        var stableSamples = 0
        while Date() < deadline {
            let area = try bluePixelCount(in: graph)
            if area > 100 && abs(area - previous) <= max(10, area / 100) {
                stableSamples += 1
                if stableSamples >= 3 { return area }
            } else {
                stableSamples = 0
            }
            previous = area
            Thread.sleep(forTimeInterval: 0.25)
        }
        XCTFail("The rendered graph did not settle at its full height")
        return previous
    }

    private func waitForBarArea(in graph: XCUIElement, minimum: Double) throws {
        let deadline = Date().addingTimeInterval(6)
        while Date() < deadline {
            if Double(try bluePixelCount(in: graph)) >= minimum { return }
            Thread.sleep(forTimeInterval: 0.1)
        }
        XCTFail("The rendered bars did not grow back to their final heights")
    }

    private func bluePixelCount(in graph: XCUIElement) throws -> Int {
        let image = try XCTUnwrap(graph.screenshot().image.cgImage)
        let width = image.width
        let height = image.height
        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        return try pixels.withUnsafeMutableBytes { bytes in
            let context = try XCTUnwrap(CGContext(
                data: bytes.baseAddress, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            var count = 0
            for offset in stride(from: 0, to: bytes.count, by: 4) {
                let red = bytes[offset]
                let green = bytes[offset + 1]
                let blue = bytes[offset + 2]
                if red < 145 && green > 90 && green < 220 && blue > 220 {
                    count += 1
                }
            }
            return count
        }
    }

    func testRegistrationRemainsVisibleAfterDeviceRotation() throws {
        let app = try makeApplication()
        app.launch()
        XCUIDevice.shared.orientation = .landscapeLeft

        let window = app.windows.firstMatch
        let register = app.buttons["プランに登録する"]
        // Foldable displays can remain tall in this pose; verify visibility using
        // the actual window bounds rather than assuming a landscape aspect ratio.
        let registrationIsVisible = NSPredicate { _, _ in
            register.isHittable && window.frame.contains(register.frame)
        }
        expectation(for: registrationIsVisible, evaluatedWith: nil)
        waitForExpectations(timeout: 5)
        XCTAssertEqual(XCUIDevice.shared.orientation, .landscapeLeft)
        XCTAssertTrue(app.buttons["アニメーションを再生"].isHittable)
    }
}
