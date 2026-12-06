import XCTest

final class TripSplitUITests: XCTestCase {
    // MARK: - Lifecycle

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Tests

    @MainActor
    func testWelcomeStartsTripList() {
        let app = launchApp()

        XCTAssertTrue(app.buttons["welcome.start"].waitForExistence(timeout: 5))
        app.buttons["welcome.start"].tap()

        XCTAssertTrue(app.buttons["trips.list.add"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testTripFormValidatesRequiredFields() {
        let app = launchApp()
        startTripList(in: app)
        app.buttons["trips.list.add"].tap()

        let saveButton = app.buttons["trip.form.save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        XCTAssertFalse(saveButton.isEnabled)

        app.textFields["trip.form.name"].tap()
        app.textFields["trip.form.name"].typeText("Bogota")
        XCTAssertFalse(saveButton.isEnabled)

        app.textFields["trip.form.destination"].tap()
        app.textFields["trip.form.destination"].typeText("Bogota")
        XCTAssertTrue(saveButton.isEnabled)
    }

    @MainActor
    func testCreateTripShowsDashboardAndQuickActions() {
        let app = launchApp()
        createTrip(in: app, name: "Bogota", destination: "Bogota")

        let tripRow = app.buttons["trip.row.Bogota"]
        XCTAssertTrue(tripRow.waitForExistence(timeout: 5))
        tripRow.tap()

        XCTAssertTrue(app.buttons["trip.detail.add-expense"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["trip.detail.add-participant"].exists)
        XCTAssertTrue(app.staticTexts["trip.summary.recentExpenses"].exists)
        XCTAssertTrue(app.staticTexts["trip.summary.balances"].exists)
    }

    @MainActor
    func testAddParticipantAndOpenBalances() {
        let app = launchApp()
        createTrip(in: app, name: "Cartagena", destination: "Cartagena")
        let tripRow = app.buttons["trip.row.Cartagena"]
        XCTAssertTrue(tripRow.waitForExistence(timeout: 5))
        tripRow.tap()

        let addParticipant = app.buttons["trip.detail.add-participant"]
        XCTAssertTrue(addParticipant.waitForExistence(timeout: 5))
        addParticipant.tap()

        let participantName = app.textFields["participant.form.name"]
        XCTAssertTrue(participantName.waitForExistence(timeout: 5))
        participantName.tap()
        participantName.typeText("Santiago")
        app.buttons["participant.form.save"].tap()

        XCTAssertTrue(app.buttons["trip.detail.participants"].waitForExistence(timeout: 5))
        app.buttons["trip.detail.balances"].tap()

        XCTAssertTrue(app.navigationBars["Balances"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            _ = launchApp()
        }
    }

    // MARK: - Helpers

    @MainActor
    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-ui-testing",
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US"
        ]
        app.launch()
        return app
    }

    @MainActor
    private func startTripList(in app: XCUIApplication) {
        XCTAssertTrue(app.buttons["welcome.start"].waitForExistence(timeout: 5))
        app.buttons["welcome.start"].tap()
        XCTAssertTrue(app.buttons["trips.list.add"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func createTrip(
        in app: XCUIApplication,
        name: String,
        destination: String
    ) {
        startTripList(in: app)
        app.buttons["trips.list.add"].tap()

        let nameField = app.textFields["trip.form.name"]
        let destinationField = app.textFields["trip.form.destination"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))

        nameField.tap()
        nameField.typeText(name)
        destinationField.tap()
        destinationField.typeText(destination)
        app.buttons["trip.form.save"].tap()

        XCTAssertTrue(app.staticTexts[name].waitForExistence(timeout: 5))
    }
}
