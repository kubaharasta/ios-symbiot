//
//  SymbiotUITests.swift
//  SymbiotUITests
//
//  Created by Michaela Masárová on 15/01/2026.
//

import XCTest

final class SymbiotUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    // MARK: - Custom UI Tests

    @MainActor
    func testTabBarNavigation_betweenAllTabs() throws {
        let app = XCUIApplication()
        app.launch()

        let tabBar = app.tabBars.firstMatch

        XCTAssertTrue(tabBar.buttons["Home"].exists)
        XCTAssertTrue(tabBar.buttons["AR"].exists)
        XCTAssertTrue(tabBar.buttons["Stats"].exists)

        tabBar.buttons["AR"].tap()
        tabBar.buttons["Stats"].tap()
        tabBar.buttons["Home"].tap()
    }

    @MainActor
    func testSettingsScreen_canBeOpenedAndClosed() throws {
        let app = XCUIApplication()
        app.launch()

        let settingsButton = app.buttons["Settings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 3.0))
        settingsButton.tap()

        let backButton = app.buttons["Back"]
        XCTAssertTrue(backButton.waitForExistence(timeout: 3.0))
        backButton.tap()

        XCTAssertTrue(settingsButton.waitForExistence(timeout: 3.0))
    }

    @MainActor
    func testHelpOverlay_showsOnInfoButtonTap() throws {
        let app = XCUIApplication()
        app.launch()

        let infoButton = app.buttons["info"].firstMatch
        XCTAssertTrue(infoButton.waitForExistence(timeout: 5.0))
        infoButton.tap()

        let overlayTitle = app.staticTexts["Interact with your Symbiot"]
        XCTAssertTrue(overlayTitle.waitForExistence(timeout: 5.0))
    }
}
