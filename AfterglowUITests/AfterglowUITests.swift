import XCTest

@MainActor
final class AfterglowUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    func testMonthlyEditionPreviewReadAndShare() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        app.buttons["Collection"].tap()
        app.buttons["openEditions"].tap()
        XCTAssertTrue(app.buttons["closeEditions"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["shareEdition"].exists)
        screenshot("Editions-Sample")
        app.buttons["closeEditions"].tap()

        for index in 0..<2 {
            let create = app.buttons[index == 0 ? "Make your first cover" : "Another day, another cover"]
            app.swipeUp()
            create.tap()
            app.buttons["useSample"].tap()
            app.buttons["saveCover"].tap()
            XCTAssertTrue(app.buttons["shareCover"].waitForExistence(timeout: 8))
            app.navigationBars["The finished issue"].buttons["Done"].tap()
        }
        app.swipeDown()
        app.buttons["openEditions"].tap()
        XCTAssertTrue(app.buttons["readEdition"].waitForExistence(timeout: 5))
        screenshot("Editions-My-Month")
        app.swipeUp()
        app.buttons["readEdition"].tap()
        XCTAssertTrue(app.buttons["Next moment"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Previous moment"].isEnabled)
        app.buttons["Next moment"].tap()
        XCTAssertFalse(app.buttons["Next moment"].isEnabled)
        XCTAssertTrue(app.buttons["Previous moment"].isEnabled)
        screenshot("Editions-Reader")
        app.buttons["Previous moment"].tap()
        XCTAssertFalse(app.buttons["Previous moment"].isEnabled)
        app.buttons["closeEditionReader"].tap()
        app.buttons["shareEdition"].tap()
        XCTAssertTrue(app.otherElements["ActivityListView"].waitForExistence(timeout: 8) || app.buttons["Copy"].waitForExistence(timeout: 3))
        screenshot("Editions-Share")
        app.terminate()
        app.launch()
        app.buttons["Collection"].tap()
        app.buttons["openEditions"].tap()
        XCTAssertTrue(app.staticTexts["2 moments kept"].exists)
    }

    func testEditionPreviewWithAccessibilityText() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        app.buttons["Collection"].tap()
        app.buttons["openEditions"].tap()
        XCTAssertTrue(app.buttons["closeEditions"].waitForExistence(timeout: 5))
        app.swipeUp()
        app.swipeUp()
        XCTAssertTrue(app.buttons["Start with your first cover"].isHittable)
        screenshot("Editions-Large-Text")
        app.buttons["Start with your first cover"].tap()
        XCTAssertTrue(app.buttons["openEditions"].waitForExistence(timeout: 5))
    }

    func testATabNavigationStartsAtTop() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        app.buttons["Studio"].tap()
        app.swipeUp()
        app.swipeUp()
        app.buttons["Today"].tap()
        XCTAssertTrue(app.buttons["Make this cover yours"].isHittable, "Returning to Today should show its cover, not retain Studio's scroll offset")
        screenshot("Audit-Today-After-Studio")
    }

    func testBEditorDraftSurvivesPlusAndRejectsBlankTitle() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        app.buttons["createCover"].tap()
        XCTAssertTrue(app.buttons["useSample"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["saveCover"].isEnabled)
        app.buttons["useSample"].tap()
        // Keep the headline above the pinned save bar before the keyboard moves the layout.
        app.swipeUp()
        let title = app.descendants(matching: .any).matching(identifier: "coverTitle").firstMatch
        XCTAssertTrue(title.isHittable)
        title.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        title.press(forDuration: 1.2)
        if app.menuItems["Select All"].waitForExistence(timeout: 2) { app.menuItems["Select All"].tap() }
        else {
            let current = title.value as? String ?? ""
            title.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        }
        title.typeText(" \n ")
        XCTAssertFalse(app.buttons["saveCover"].isEnabled)
        title.typeText("My weekend story")
        app.buttons["Done"].tap()
        app.swipeUp()
        app.buttons.containing(.staticText, identifier: "Postcard").firstMatch.tap()
        app.buttons["saveCover"].tap()
        XCTAssertTrue(app.buttons["Close Plus"].waitForExistence(timeout: 5))
        app.buttons["Close Plus"].tap()
        app.swipeDown()
        XCTAssertTrue((title.value as? String ?? "").contains("My weekend story"))
        app.buttons["Cancel"].tap()
    }

    func testCreateSharePersistAndDeleteCover() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["createCover"].waitForExistence(timeout: 10))
        screenshot("01-Today")
        app.buttons["createCover"].tap()
        XCTAssertTrue(app.buttons["useSample"].waitForExistence(timeout: 5))
        screenshot("02-Editor")
        app.buttons["useSample"].tap()
        app.buttons["saveCover"].tap()
        XCTAssertTrue(app.buttons["shareCover"].waitForExistence(timeout: 8))
        screenshot("03-Finished-Cover")
        app.buttons["shareCover"].tap()
        XCTAssertTrue(app.otherElements["ActivityListView"].waitForExistence(timeout: 5) || app.buttons["Copy"].waitForExistence(timeout: 3))
        screenshot("04-Share")
        app.terminate()
        app.launch()
        app.buttons["Collection"].tap()
        XCTAssertTrue(app.buttons.matching(identifier: "savedCover").firstMatch.waitForExistence(timeout: 5))
        screenshot("05-Collection")
        app.buttons.matching(identifier: "savedCover").firstMatch.tap()
        app.buttons["Delete cover"].tap()
        let confirmation = app.alerts["Delete this cover from your collection?"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        confirmation.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["shareCover"].exists)
        app.buttons["Delete cover"].tap()
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        confirmation.buttons.matching(identifier: "confirmDeleteCover").firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Your first issue is waiting."].waitForExistence(timeout: 5))
    }

    func testSettingsPrivacyAndPhotoPickerCancellation() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout: 10))
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Privacy & your photos"].waitForExistence(timeout: 10))
        app.buttons["Privacy & your photos"].tap()
        XCTAssertTrue(app.staticTexts["Your life stays yours."].waitForExistence(timeout: 5))
        screenshot("Audit-Privacy")
        app.buttons["closePrivacy"].tap()
        app.buttons["closeSettings"].tap()
        app.buttons["createCover"].tap()
        app.buttons["Choose your photo"].tap()
        let pickerCancel = app.navigationBars.matching(NSPredicate(format: "identifier != %@", "Your next issue"))
            .buttons.matching(identifier: "Cancel").firstMatch
        XCTAssertTrue(pickerCancel.waitForExistence(timeout: 5))
        pickerCancel.tap()
        XCTAssertTrue(pickerCancel.waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.buttons["useSample"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["saveCover"].isEnabled)
        app.navigationBars["Your next issue"].buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["createCover"].waitForExistence(timeout: 5))
    }

    func testPlusAndPremiumPreview() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        app.buttons["upgrade"].tap()
        XCTAssertTrue(app.buttons["purchasePlus"].waitForExistence(timeout: 8))
        screenshot("06-Afterglow-Plus")
        app.swipeUp()
        XCTAssertTrue(app.buttons["Restore purchases"].exists)
        app.buttons["Close Plus"].tap()
        app.buttons["Studio"].tap()
        screenshot("07-Studio")
        app.buttons.containing(.staticText, identifier: "The Postcard").firstMatch.tap()
        XCTAssertTrue(app.buttons["saveCover"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["saveCover"].label.contains("Unlock"))
    }

    func testZMonthlyPurchaseAndRestore() throws {
        let app = XCUIApplication()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["AFTERGLOW_UI_TEST_COLLECTION"] = UUID().uuidString
        app.launch()
        app.buttons["upgrade"].tap()
        XCTAssertTrue(app.buttons["purchasePlus"].waitForExistence(timeout: 8))
        app.swipeUp()
        app.buttons["monthlyPlan"].tap()
        XCTAssertTrue(app.buttons["purchasePlus"].isEnabled)
        app.buttons["purchasePlus"].tap()
        let disclosure = "For testing purposes only. You will not be charged for confirming this purchase."
        XCTAssertTrue(app.staticTexts[disclosure].waitForExistence(timeout: 5) || springboard.staticTexts[disclosure].waitForExistence(timeout: 5), "Only confirm an explicitly identified Xcode test purchase")
        screenshot("08-Test-Purchase")
        if app.buttons["Subscribe"].exists { app.buttons["Subscribe"].tap() }
        else { springboard.buttons["Subscribe"].tap() }
        if app.buttons["Done"].waitForExistence(timeout: 3) { app.buttons["Done"].tap() }
        else if springboard.buttons["Done"].exists { springboard.buttons["Done"].tap() }
        XCTAssertTrue(app.staticTexts["plusActive"].waitForExistence(timeout: 10))
        app.swipeUp()
        app.buttons["Restore purchases"].tap()
        let auth = springboard.alerts["Sign in with Apple Account"]
        if auth.waitForExistence(timeout: 5) {
            XCTAssertTrue(auth.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "[Environment: Xcode]")).firstMatch.exists)
            auth.buttons["OK"].tap()
        }
        XCTAssertTrue(app.alerts["Afterglow Plus"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Your Plus membership has been restored."].exists)
        app.alerts.buttons["OK"].tap()
        screenshot("09-Plus-Active")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["upgrade"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["upgrade"].label.contains("PLUS MEMBER"))
    }

    private func screenshot(_ name: String) {
        // Let the visual transition settle before capturing a review artifact.
        Thread.sleep(forTimeInterval: 0.6)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
