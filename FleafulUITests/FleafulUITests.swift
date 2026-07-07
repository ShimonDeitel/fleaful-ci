import XCTest

final class FleafulUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestReset"]
        app.launch()
        return app
    }

    func testLogSaleWithHaggleSlider() throws {
        let app = launchApp()

        let logButton = app.buttons["logSaleButton"]
        XCTAssertTrue(logButton.waitForExistence(timeout: 5))
        logButton.tap()

        let nameField = app.textFields["itemNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Lamp")

        let askingField = app.textFields["itemAskingField"]
        askingField.tap()
        askingField.typeText("20")

        let slider = app.sliders["haggleSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 5))
        slider.adjust(toNormalizedSliderPosition: 0.5)

        let saveButton = app.buttons["itemSaveButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["Lamp"].waitForExistence(timeout: 5), "New sale item did not appear")
    }

    func testAddSecondDayHitsFreeLimitAndShowsPaywall() throws {
        let app = launchApp()

        let addDayButton = app.buttons["addDayButton"]
        XCTAssertTrue(addDayButton.waitForExistence(timeout: 5))
        addDayButton.tap()

        XCTAssertTrue(app.staticTexts["Fleaful Pro"].waitForExistence(timeout: 5), "Paywall did not appear when exceeding the free sale-day limit")
    }

    func testKeyboardDismissesOnTapOutside() throws {
        let app = launchApp()

        app.buttons["logSaleButton"].tap()
        let nameField = app.textFields["itemNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Test")
        XCTAssertTrue(app.keyboards.element.exists)

        app.staticTexts["Haggle Slider"].tap()

        let keyboardGone = !app.keyboards.element.exists
        XCTAssertTrue(keyboardGone || !app.keyboards.element.isHittable, "Keyboard did not dismiss on tap outside")
    }

    func testSettingsTabShowsRestorePurchases() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.staticTexts["Restore Purchases"].waitForExistence(timeout: 5))
    }
}
