import XCTest

final class DemoRecordingUITests: XCTestCase {

    func testRecordDemo() {
        let app = XCUIApplication()
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")

        // MARK: - Step 1: Open Settings and enable Shiin IME keyboard
        print("[Demo] Opening Settings...")
        settings.launch()
        sleep(3)

        print("[Demo] Navigating to General...")
        scrollAndTapFirst(settings: settings, label: "General")
        sleep(2)

        print("[Demo] Navigating to Keyboard...")
        scrollAndTapFirst(settings: settings, label: "Keyboard")
        sleep(2)

        print("[Demo] Navigating to Keyboards...")
        scrollAndTapFirst(settings: settings, label: "Keyboards")
        sleep(2)

        print("[Demo] Looking for Add New Keyboard...")
        scrollAndTapFirst(settings: settings, label: "Add New Keyboard...")
        sleep(2)

        print("[Demo] Looking for Shiin IME...")
        scrollAndTapFirst(settings: settings, label: "Shiin IME")
        sleep(2)

        print("[Demo] Keyboard enabled. Returning to app...")
        settings.terminate()
        sleep(2)

        // MARK: - Step 2: Launch demo app
        print("[Demo] Launching demo app...")
        app.launch()
        sleep(3)

        // MARK: - Step 3: Tap text field
        print("[Demo] Tapping text field...")
        let textField = app.textFields["demoTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 10), "Text field should exist")
        textField.tap()
        sleep(3)

        dumpUI(app: app, tag: "after-text-field-tap")

        // MARK: - Step 4: Switch to Shiin IME via globe
        let kButton = app.buttons["k"].firstMatch
        if !kButton.exists {
            print("[Demo] Shiin keyboard not active. Trying globe...")
            trySwitchKeyboard(app: app)
            sleep(2)
            dumpUI(app: app, tag: "after-keyboard-switch")
        }

        // MARK: - Step 5: Type "ktk"
        let kBtn = app.buttons["k"].firstMatch
        let tBtn = app.buttons["t"].firstMatch

        print("[Demo] k exists: \(kBtn.exists), t exists: \(tBtn.exists)")

        guard kBtn.exists && tBtn.exists else {
            print("[Demo] ERROR: Shiin keyboard keys not found!")
            XCTAssertTrue(false, "Shiin IME keyboard keys not found")
            return
        }

        print("[Demo] Typing k...")
        kBtn.tap()
        sleep(1)
        print("[Demo] Typing t...")
        tBtn.tap()
        sleep(1)
        print("[Demo] Typing k...")
        kBtn.tap()
        sleep(4)

        dumpUI(app: app, tag: "after-typing")

        // MARK: - Step 6: Select candidate
        let kitakuButton = app.buttons["帰宅"].firstMatch
        if kitakuButton.exists {
            print("[Demo] Found 帰宅, tapping...")
            kitakuButton.tap()
            sleep(2)
        } else {
            print("[Demo] 帰宅 not found, trying first multi-char button...")
            let buttons = app.buttons.allElementsBoundByIndex
            for button in buttons {
                if button.exists && button.label.count > 1 &&
                   !["space", "return", "⌫", "🌐", "shift", "Emoji", "Dictate"].contains(button.label) {
                    print("[Demo] Tapping candidate: \(button.label)")
                    button.tap()
                    sleep(2)
                    break
                }
            }
        }

        sleep(3)
        print("[Demo] Test completed")
    }

    // MARK: - Helper Functions

    func scrollAndTapFirst(settings: XCUIApplication, label: String) {
        let tables = settings.tables
        let table = tables.firstMatch

        let staticText = settings.staticTexts[label].firstMatch
        let cell = tables.cells.containing(.staticText, identifier: label).firstMatch

        if staticText.exists {
            print("[Demo]   Found '\(label)' as staticText")
            staticText.tap()
            return
        }
        if cell.exists {
            print("[Demo]   Found '\(label)' as cell")
            cell.tap()
            return
        }

        print("[Demo]   Scrolling to find '\(label)'...")
        for i in 0..<5 {
            table.swipeUp()
            sleep(1)

            if staticText.exists {
                print("[Demo]   Found '\(label)' after scroll \(i+1)")
                staticText.tap()
                return
            }
            if cell.exists {
                print("[Demo]   Found '\(label)' as cell after scroll \(i+1)")
                cell.tap()
                return
            }
        }

        print("[Demo]   WARNING: '\(label)' not found after scrolling")
    }

    func trySwitchKeyboard(app: XCUIApplication) {
        let labels = ["Next keyboard", "Next Keyboard", "Globe", "🌐", "Emoji", "keyboard"]
        for label in labels {
            let button = app.buttons[label].firstMatch
            if button.exists {
                print("[Demo]   Tapping '\(label)' to switch keyboard...")
                button.tap()
                sleep(2)

                let shiinOption = app.buttons["Shiin IME"].firstMatch
                if shiinOption.exists {
                    print("[Demo]   Found Shiin IME in picker")
                    shiinOption.tap()
                    sleep(2)
                    return
                }

                if app.buttons["k"].firstMatch.exists {
                    print("[Demo]   'k' appeared after tap")
                    return
                }
            }
        }

        print("[Demo]   Trying coordinate-based globe tap...")
        let coordinate = app.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.95))
        coordinate.tap()
        sleep(2)

        let shiinOption = app.buttons["Shiin IME"].firstMatch
        if shiinOption.exists {
            shiinOption.tap()
            sleep(2)
        }
    }

    func dumpUI(app: XCUIApplication, tag: String) {
        print("[Demo] === UI Dump: \(tag) ===")
        let buttons = app.buttons.allElementsBoundByIndex
        print("[Demo] Buttons (\(buttons.count)):")
        for (i, b) in buttons.enumerated() {
            print("[Demo]   [\(i)] '\(b.label)' exists=\(b.exists)")
        }
        let texts = app.staticTexts.allElementsBoundByIndex
        print("[Demo] StaticTexts (\(texts.count)):")
        for (i, t) in texts.enumerated() {
            print("[Demo]   [\(i)] '\(t.label)'")
        }
        print("[Demo] === End Dump ===")
    }
}
