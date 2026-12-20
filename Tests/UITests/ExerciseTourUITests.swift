import XCTest

/// Opens units that between them use every kind of exercise, and plays each to the end.
/// A control that does not fit on the screen cannot be tapped, so this also checks the layout.
final class ExerciseTourUITests: XCTestCase {
    @MainActor private lazy var app = XCUIApplication()

    @MainActor
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// Saves a picture of each exercise when a folder was given, to look the screens over by eye.
    @MainActor
    private func shot(_ name: String) {
        guard let folder = ProcessInfo.processInfo.environment["SHOTS_DIR"] else { return }
        // Lets the entrance animation settle, so the picture shows the finished screen.
        Thread.sleep(forTimeInterval: 0.7)
        let url = URL(fileURLWithPath: folder).appendingPathComponent("\(name).png")
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
    }

    @MainActor
    private func play(_ units: [String], landscape: Bool = false) {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = landscape ? .landscapeLeft : .portrait
        for unit in units {
            app.launchArguments = ["-uiTesting", "-skipSplash", "-seedProfile", "-unit", unit]
            app.launch()
            XCTAssertTrue(element("exitSession").waitForExistence(timeout: 10), "\(unit) did not open")
            var steps = 0
            var exercise = 0
            shot("\(unit)-\(landscape ? "L" : "P")-00")
            while !element("finishSession").exists, steps < 160 {
                steps += 1
                if element("nextButton").exists {
                    XCTAssertTrue(element("nextButton").isHittable, "\(unit): the next button is off screen")
                    element("nextButton").tap()
                    exercise += 1
                    shot("\(unit)-\(landscape ? "L" : "P")-\(exercise < 10 ? "0" : "")\(exercise)")
                } else if element("storyNextPage").exists {
                    element("storyNextPage").tap()
                } else if element("helpButton").exists {
                    element("helpButton").tap()
                } else {
                    _ = element("nextButton").waitForExistence(timeout: 1)
                }
            }
            XCTAssertTrue(element("finishSession").waitForExistence(timeout: 5), "\(unit) did not reach its end")
            XCTAssertTrue(element("finishSession").isHittable)
            shot("\(unit)-\(landscape ? "L" : "P")-end")
            app.terminate()
        }
        XCUIDevice.shared.orientation = .portrait
    }

    @MainActor
    func testLettersAndSounds() {
        play(["l-vogais", "l-ditongos-1"])
    }

    @MainActor
    func testSyllablesAndWords() {
        play(["s-silabas-1", "s-palavras-1-1", "s-caso-ch"])
    }

    @MainActor
    func testSentencesAndStories() {
        play(["f-frases-1-1", "f-historia-um-dia-na-praia"])
    }

    @MainActor
    func testNumbers() {
        play(["m-contar-5", "m-comparar-10", "m-ordenar-10", "m-somar-5", "m-subtrair-5", "m-problemas-1"])
    }

    @MainActor
    func testShapesMoneyAndTime() {
        play(["m-figuras", "m-padroes", "m-pares", "m-dezenas", "m-tabuada-2", "m-dinheiro-1", "m-horas-1"])
    }

    @MainActor
    func testLandscape() {
        play(["l-vogais", "s-palavras-1-1", "m-dinheiro-1"], landscape: true)
    }
}
