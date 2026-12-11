import XCTest

/// Check only, not for merging: sends one message from the keyboard in the `kbd-chat` demo chat
/// (it exists on the base too), so a Reduce Motion recording of the base and of a branch can be
/// compared frame by frame around the send.
final class ZzSendArrowProbeUITests: XCTestCase {
    @MainActor func testSendFromTheKeyboard() {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchEnvironment["CMUX_MOBILE_MOCK_AUTH"] = "1"
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-cmux-mobile-no-restore",
                                "-cmuxMobile.setupComplete", "YES", "-cmuxMobile.settings.appearance", "dark",
                                "-cmux-mobile-demo", "kbd-chat", "-devswitch.features.voice", "off"]
        app.launch()
        let field = app.textViews["chat.composer.field"]
        let collapsed = app.descendants(matching: .any)["agentChat.composer.collapsed"].firstMatch
        let deadline = Date().addingTimeInterval(30)
        while Date() < deadline, !field.exists, !collapsed.exists { Thread.sleep(forTimeInterval: 0.25) }
        if !field.exists, collapsed.exists { collapsed.tap() }
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        for _ in 0..<5 where !((field.value(forKey: "hasKeyboardFocus") as? Bool) ?? false) {
            field.tap()
            Thread.sleep(forTimeInterval: 1)
        }
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 10))
        field.typeText("how are u")
        Thread.sleep(forTimeInterval: 1.5)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); shot.name = "probe-typed"; shot.lifetime = .keepAlways; add(shot)
        app.buttons["Send"].firstMatch.tap()
        Thread.sleep(forTimeInterval: 3)
        let after = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); after.name = "probe-sent"; after.lifetime = .keepAlways; add(after)
    }
}
