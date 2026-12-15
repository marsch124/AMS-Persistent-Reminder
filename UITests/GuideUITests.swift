import XCTest

/// 0.6: How it works is a picture guide. One screen test finds it by its identifier;
/// `testGuidePictures` (only with TEST_RUNNER_GUIDE_SHOTS=<folder>) takes its pictures for Tools/guide-pictures.py.
final class GuideUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    /// Settings › How it works opens the picture guide; a picture opens bigger and Done closes it.
    func testGuideOpens() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        XCTAssertTrue(app.buttons["tab-settings"].waitForExistence(timeout: 120))
        app.buttons["tab-settings"].tap()
        XCTAssertTrue(app.buttons["settings-done"].waitForExistence(timeout: 20))
        let how = app.buttons["how-it-works"]
        XCTAssertTrue(app.scrollTo(how))
        how.tap()
        XCTAssertTrue(app.descendants(matching: .any)["guide"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.descendants(matching: .any)["guide-course"].exists)
        let picture = app.buttons["guide-picture-reminders"]
        XCTAssertTrue(picture.waitForExistence(timeout: 20))
        // With TEST_RUNNER_GUIDE_SHOTS: pictures of the guide itself, to look at before a release.
        let shots = ProcessInfo.processInfo.environment["GUIDE_SHOTS"]
        func look(_ name: String) {
            guard let shots else { return }
            sleep(2)
            try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(shots)/app-\(name).png"))
        }
        look("guide-1")
        if shots != nil {
            for i in 2...4 { app.swipeUp(); look("guide-\(i)") }
            for _ in 2...4 { app.swipeDown() }
            sleep(1)
        }
        picture.tap()
        let done = app.buttons["guide-viewer-done"]
        XCTAssertTrue(done.waitForExistence(timeout: 20))
        look("viewer")
        done.tap()
        XCTAssertTrue(done.waitForNonExistence(timeout: 20))
    }

    // MARK: Pictures

    private var folder: String?

    /// Writes the whole screen and the frames (in points) of the named elements, for the cutting tool.
    private func snap(_ name: String, _ els: [String: XCUIElement]) {
        guard let folder else { return }
        func frames() -> [String: [Double]] {
            var out: [String: [Double]] = [:]
            for (k, el) in els {
                let e = el.firstMatch
                guard e.exists else { continue }
                let f = e.frame
                out[k] = [f.minX, f.minY, f.width, f.height].map { Double($0) }
            }
            return out
        }
        // Wait until the page stands still, so the frames match the picture.
        sleep(2)
        var before = frames()
        var png = XCUIScreen.main.screenshot().pngRepresentation
        for _ in 0..<5 {
            let after = frames()
            if after == before { break }
            sleep(1)
            before = frames()
            png = XCUIScreen.main.screenshot().pngRepresentation
        }
        try? png.write(to: URL(fileURLWithPath: "\(folder)/\(name).png"))
        let size = XCUIApplication().windows.firstMatch.frame.size
        let json: [String: Any] = ["size": [Double(size.width), Double(size.height)], "frames": before]
        if let data = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys]) {
            try? data.write(to: URL(fileURLWithPath: "\(folder)/\(name).json"))
        }
    }

    func testGuidePictures() throws {
        guard let f = ProcessInfo.processInfo.environment["GUIDE_SHOTS"] else { throw XCTSkip("guide pictures only on request") }
        folder = f
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-sample", "-guide"]
        app.launch()
        let any = app.descendants(matching: .any)
        XCTAssertTrue(app.buttons["new-reminder"].waitForExistence(timeout: 120))

        // 1. The Reminders screen.
        snap("reminders", ["heading": any["heading"].firstMatch, "waiting": any["tick-Take vitamins"],
                           "edit": any["edit-Call the dentist"], "plus": app.buttons["new-reminder"],
                           "done": app.buttons["done-button"], "tabbar": app.buttons["tab-settings"],
                           "parking": any["row-Pay the parking"], "plants": any["tick-Water the plants"]])

        // 2. One row, swiped left.
        any["tick-Water the plants"].swipeLeft()
        sleep(1)
        snap("row-swiped", ["row": any["row-Water the plants"], "pause": app.buttons["Pause"], "later": app.buttons["Later"],
                            "delete": app.buttons["Delete"], "vitamins": any["row-Take vitamins"], "dentist": any["row-Call the dentist"]])
        any["heading"].firstMatch.tap()
        sleep(2)

        // 3. A new reminder: what and when.
        app.buttons["new-reminder"].tap()
        let field = any.matching(identifier: "title-field").firstMatch
        if !field.waitForExistence(timeout: 10) { app.buttons["new-reminder"].tap() }
        XCTAssertTrue(field.waitForExistence(timeout: 20))
        app.typeText("Take vitamins\n")
        app.buttons["quick-tomorrowMorning"].tap()
        snap("new", ["title": field, "quick": app.buttons["quick-inTenMinutes"], "day": any["day-picker"],
                     "hour": app.buttons["hour-8"], "summary": any["due-summary"], "cancel": app.buttons["cancel"],
                     "save": app.buttons["save"]])

        // 4. Repeat and colour.
        let onDays = app.buttons["repeat-weekdays"]
        app.swipeUp()
        sleep(1)
        _ = app.scrollTo(onDays)
        app.buttons["repeat-daily"].tap()
        let pink = app.buttons["colour-pink"]
        _ = app.scrollTo(pink)
        pink.tap()
        snap("repeat", ["daily": app.buttons["repeat-daily"], "weekdays": onDays, "after": any["after-done"],
                        "pink": pink, "none": app.buttons["colour-none"]])

        // 5. Nudging: every, louder, sound, stop.
        let stop = app.switches["stop-switch"]
        _ = app.scrollTo(stop)
        stop.switches.firstMatch.tap()
        let stopTime = any["stop-time"]
        _ = app.scrollTo(stopTime)
        snap("nudging", ["louder": app.switches["louder-switch"], "stop": stop, "stoptime": stopTime,
                         "note": any["louder-note"]])

        // 6. Shortcut + pause on the page.
        let pick = app.buttons["pick-shortcut"]
        _ = app.scrollTo(pick)
        pick.tap()
        XCTAssertTrue(app.buttons["shortcut-option-Coffee timer"].waitForExistence(timeout: 20))
        snap("shortcuts", ["first": app.buttons["shortcut-option-Coffee timer"], "load": app.buttons["load-shortcuts"],
                           "picker": any["shortcut-picker"]])
        app.buttons["shortcut-option-Coffee timer"].tap()
        let toggle = app.switches["tick-when-run"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 20))
        let pause = any["pause-choice"]
        _ = app.scrollTo(pause)
        if pause.exists { pause.buttons["Tomorrow"].tap() }
        snap("shortcut-pause", ["field": app.textFields["shortcut-field"], "pick": pick, "try": app.buttons["try-shortcut"],
                                "tick": toggle, "pause": pause, "pausesummary": any["pause-summary"]])

        // 7. Note and link.
        let note = any["note-field"]
        _ = app.scrollTo(note)
        note.tap()
        note.typeText("Two with breakfast")
        app.staticTexts["NOTE"].firstMatch.tap()
        let kind = app.segmentedControls["action-kind"]
        _ = app.scrollTo(kind)
        kind.buttons["Link"].tap()
        let address = any["link-address"]
        if address.waitForExistence(timeout: 3) { address.tap(); address.typeText("example.com\n") }
        app.swipeUp()
        snap("note-link", ["note": note, "kind": kind, "address": address, "try": app.buttons["try-action"],
                           "hint": any["action-hint"]])
        app.buttons["cancel"].tap()
        XCTAssertTrue(app.buttons["new-reminder"].waitForExistence(timeout: 20))

        // 8. A place.
        app.buttons["new-reminder"].tap()
        XCTAssertTrue(field.waitForExistence(timeout: 20))
        app.typeText("Bring in the post\n")
        let place = app.switches["place-switch"]
        _ = app.scrollTo(place)
        place.switches.firstMatch.tap()
        let here = app.buttons["place-use-here"]
        if here.waitForExistence(timeout: 3) { here.tap() }
        let map = any["place-map"]
        _ = map.waitForExistence(timeout: 8)
        sleep(3)
        _ = app.scrollTo(any["place-when"])
        snap("place", ["switch": place, "name": any["place-name"], "here": here, "map": map,
                       "radius": app.buttons["place-radius-200"], "when": any["place-when"]])
        app.buttons["cancel"].tap()
        XCTAssertTrue(app.buttons["new-reminder"].waitForExistence(timeout: 20))

        // 9. Done.
        app.buttons["tab-settings"].tap()
        XCTAssertTrue(app.buttons["settings-done"].waitForExistence(timeout: 20))
        snap("settings", ["heading": any["heading"].firstMatch, "done": app.buttons["settings-done"],
                          "pause": any["all-nudges-choice"], "shortcuts": app.buttons["settings-shortcuts"]])
        app.buttons["settings-done"].tap()
        XCTAssertTrue(any["done-hero"].waitForExistence(timeout: 20))
        snap("done", ["hero": any["done-hero"], "walk": any["done-Morning walk"], "car": any["done-Book the car service"]])
        app.navigationBars.buttons.firstMatch.tap()

        // 10. Settings further down: quiet hours, later buttons, keep it safe.
        let quiet = app.switches["quiet-switch"]
        _ = app.scrollTo(quiet)
        if quiet.value as? String != "1" { quiet.switches.firstMatch.tap() }
        let later = any["later-twoHours"]
        _ = app.scrollTo(later)
        snap("settings-nudges", ["quiet": quiet, "from": any["quiet-from"], "later": later, "later10": any["later-tenMinutes"],
                                 "louder": app.switches["louder-switch"]])
        let cloud = app.switches["cloud-switch"]
        _ = app.scrollTo(cloud)
        app.swipeUp()
        snap("settings-safe", ["cloud": cloud, "saved": any["cloud-saved-line"], "bring": app.buttons["cloud-bring-back"],
                               "save": app.buttons["copy-save"], "copyback": app.buttons["copy-bring-back"],
                               "how": app.buttons["how-it-works"], "version": any["version"]])
    }
}
