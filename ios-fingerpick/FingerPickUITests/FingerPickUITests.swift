//
//  FingerPickUITests.swift
//  FingerPickUITests
//
//  Created by Rork on May 31, 2026.
//

import XCTest

final class FingerPickUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it's important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testWheelIsReadyAndSkyjoStartsInTwoTaps() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["start.games"].waitForExistence(timeout: 15))
        app.buttons["start.games"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Skyjo")

        let skyjo = app.buttons["Skyjo"].firstMatch
        XCTAssertTrue(skyjo.waitForExistence(timeout: 5))
        skyjo.tap()
        let start = app.buttons["C'est parti"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()
        XCTAssertTrue(app.buttons["Ajouter une manche"].waitForExistence(timeout: 5) || app.navigationBars["Skyjo"].exists)
    }

    @MainActor
    func testWheelAnnouncesAWinner() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["start.games"].waitForExistence(timeout: 15))
        // Les prénoms peuvent rester d'un lancement précédent.
        for name in ["Léa", "Tom"] where !app.buttons["Retirer \(name)"].exists {
            app.buttons["Ajouter un joueur au clavier"].tap()
            let field = app.alerts.textFields.firstMatch
            XCTAssertTrue(field.waitForExistence(timeout: 5))
            field.typeText(name)
            app.alerts.buttons["Ajouter"].tap()
            XCTAssertTrue(app.buttons["Retirer \(name)"].waitForExistence(timeout: 5))
        }
        app.buttons["Lancer la roue"].tap()
        XCTAssertTrue(app.buttons["Choisir un jeu"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
