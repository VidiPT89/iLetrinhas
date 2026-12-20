import XCTest

final class MainPathUITests: XCTestCase {
    @MainActor private lazy var app = XCUIApplication()

    @MainActor
    private func launch(_ arguments: [String]) {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app.launchArguments = ["-uiTesting"] + arguments
        app.launch()
    }

    @MainActor
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// Saves a screenshot when a folder was given, for the README.
    @MainActor
    private func shot(_ name: String) {
        guard let folder = ProcessInfo.processInfo.environment["SHOTS_DIR"] else { return }
        let url = URL(fileURLWithPath: folder).appendingPathComponent("\(name).png")
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
    }

    @MainActor
    private func passGate() {
        XCTAssertTrue(element("gateField").waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["gateQuestion"].label.contains("sete") || app.staticTexts["gateQuestion"].label.contains("seven"))
        element("gateField").tap()
        element("gateField").typeText("56")
        element("gateConfirm").tap()
    }

    /// Plays whatever exercise is on screen until the session ends.
    @MainActor
    private func playSession() {
        var steps = 0
        while !element("finishSession").exists, steps < 150 {
            steps += 1
            if element("nextButton").exists {
                element("nextButton").tap()
            } else if element("storyNextPage").exists {
                element("storyNextPage").tap()
            } else if element("choice-0").exists, element("choice-0").isEnabled, steps.isMultiple(of: 2) {
                element("choice-0").tap()
            } else if element("helpButton").exists {
                element("helpButton").tap()
            } else {
                _ = element("nextButton").waitForExistence(timeout: 1)
            }
        }
        XCTAssertTrue(element("finishSession").waitForExistence(timeout: 5), "The session did not reach its end")
    }

    @MainActor
    func testOpeningShowsTheAuthorAndThenLeaves() {
        launch(["-holdSplash"])
        XCTAssertTrue(app.staticTexts["Developed by David Arsénio Martins"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["https://ividi.dev/"].exists)
        XCTAssertTrue(app.staticTexts["https://github.com/VidiPT89/"].exists)
        XCTAssertEqual(app.links.count, 0, "The opening must not have links a child could follow")
        shot("01-opening")
        app.staticTexts["https://ividi.dev/"].tap()
        XCTAssertTrue(element("createProfile").waitForExistence(timeout: 8))
        XCTAssertFalse(app.staticTexts["https://ividi.dev/"].exists)
    }

    @MainActor
    func testOpeningLeavesByItself() {
        launch([])
        XCTAssertTrue(element("createProfile").waitForExistence(timeout: 12))
        XCTAssertFalse(app.staticTexts["Developed by David Arsénio Martins"].exists)
    }

    @MainActor
    func testCreateProfilePlayASessionAndVisitTheParentsArea() {
        launch(["-skipSplash"])
        XCTAssertTrue(element("createProfile").waitForExistence(timeout: 8))
        element("nicknameField").tap()
        element("nicknameField").typeText("Rita")
        shot("02-profile")
        element("createProfile").tap()

        XCTAssertTrue(element("continueButton").waitForExistence(timeout: 8))
        XCTAssertTrue(element("island-letters").exists)
        XCTAssertTrue(element("island-maths").exists)
        shot("03-map")

        element("continueButton").tap()
        XCTAssertTrue(element("exitSession").waitForExistence(timeout: 5))
        shot("04-exercise")
        playSession()
        XCTAssertTrue(element("sessionStars").exists)
        XCTAssertTrue(element("newSticker").exists)
        shot("05-reward")
        element("finishSession").tap()

        XCTAssertTrue(element("albumButton").waitForExistence(timeout: 5))
        element("albumButton").tap()
        XCTAssertTrue(app.staticTexts["albumCount"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["albumCount"].label.hasPrefix("1/"))
        shot("06-album")
        element("albumBack").tap()

        element("parentsButton").tap()
        passGate()
        XCTAssertTrue(element("closeParents").waitForExistence(timeout: 5))
        XCTAssertTrue(element("resetProgress").exists || app.staticTexts.count > 3)
        shot("07-parents")

        let tabs = app.segmentedControls["parentsTabs"]
        tabs.buttons.element(boundBy: 1).tap()
        let language = app.segmentedControls["languagePicker"]
        XCTAssertTrue(language.waitForExistence(timeout: 5))
        language.buttons["Português"].tap()
        XCTAssertTrue(app.staticTexts["Área dos pais"].waitForExistence(timeout: 3))
        language.buttons["English"].tap()
        XCTAssertTrue(app.staticTexts["Parents' area"].waitForExistence(timeout: 3))
        app.segmentedControls["appearancePicker"].buttons.element(boundBy: 2).tap()
        shot("08-settings-dark")
        app.segmentedControls["appearancePicker"].buttons.element(boundBy: 1).tap()

        tabs.buttons.element(boundBy: 2).tap()
        XCTAssertTrue(element("websiteLink").waitForExistence(timeout: 5))
        XCTAssertTrue(element("githubLink").exists)
        element("closeParents").tap()
        XCTAssertTrue(element("continueButton").waitForExistence(timeout: 5))
    }

    @MainActor
    func testAWrongAnswerKeepsTheGateClosed() {
        launch(["-skipSplash", "-seedProfile"])
        XCTAssertTrue(element("parentsButton").waitForExistence(timeout: 8))
        element("parentsButton").tap()
        XCTAssertTrue(element("gateField").waitForExistence(timeout: 5))
        element("gateField").tap()
        element("gateField").typeText("12")
        element("gateConfirm").tap()
        XCTAssertFalse(element("closeParents").waitForExistence(timeout: 2))
        XCTAssertTrue(element("gateField").exists)
        element("gateCancel").tap()
        XCTAssertTrue(element("continueButton").waitForExistence(timeout: 5))
    }

    @MainActor
    func testEveryIslandOpensAndTheMapWorksInLandscape() {
        launch(["-skipSplash", "-seedProfile"])
        XCTAssertTrue(element("continueButton").waitForExistence(timeout: 8))
        for world in ["letters", "words", "stories", "maths"] {
            element("island-\(world)").tap()
            XCTAssertTrue(element("worldBack").waitForExistence(timeout: 5), "\(world) did not open")
            element("worldBack").tap()
            XCTAssertTrue(element("island-\(world)").waitForExistence(timeout: 5))
        }
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(element("continueButton").waitForExistence(timeout: 5))
        XCTAssertTrue(element("continueButton").isHittable)
        shot("09-map-landscape")
        element("continueButton").tap()
        XCTAssertTrue(element("exitSession").waitForExistence(timeout: 5))
        shot("10-exercise-landscape")
        element("exitSession").tap()
        element("leaveSession").tap()
        XCTAssertTrue(element("continueButton").waitForExistence(timeout: 5))
        XCUIDevice.shared.orientation = .portrait
    }
}
