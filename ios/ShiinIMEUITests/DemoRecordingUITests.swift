import XCTest

final class DemoRecordingUITests: XCTestCase {

    /// Records a demo of the Shiin IME keyboard.
    /// The keyboard is pre-enabled via simulator preferences plist edit.
    /// This test:
    /// 1. Launches the demo app
    /// 2. Taps the text field to bring up the keyboard
    /// 3. Switches to Shiin IME via globe icon if needed
    /// 4. Types "ktk" (consonants)
    /// 5. Selects the "帰宅" candidate
    func testRecordDemo() {
        let app = XCUIApplication()

        // MARK: - Step 1: Launch the demo app

        app.launch()
        sleep(3)

        // MARK: - Step 2: Tap the text field to bring up keyboard

        let textField = app.textFields["demoTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 10), "Text field should exist")
        textField.tap()
        sleep(3)

        // MARK: - Step 3: Ensure Shiin IME keyboard is active

        // Check if we're already on the Shiin keyboard by looking for its keys
        let kButton = app.buttons["k"]

        if !kButton.exists {
            // Shiin keyboard is not active. Try to switch via globe/next-keyboard button.
            // The globe icon on the system keyboard has various accessibility labels.
            let possibleGlobeLabels = ["Next keyboard", "Next Keyboard", "keyboard", "Globe", "🌐", "Earth"]

            var switched = false
            for label in possibleGlobeLabels {
                let button = app.buttons[label]
                if button.exists {
                    button.tap()
                    sleep(2)

                    // Check if a keyboard picker appeared
                    let shiinOption = app.buttons["Shiin IME"]
                    let shiinStatic = app.staticTexts["Shiin IME"]
                    if shiinOption.exists {
                        shiinOption.tap()
                        switched = true
                        sleep(2)
                        break
                    } else if shiinStatic.exists {
                        shiinStatic.tap()
                        switched = true
                        sleep(2)
                        break
                    }

                    // If no picker, the tap might have cycled to the next keyboard
                    if app.buttons["k"].exists {
                        switched = true
                        break
                    }
                }
            }

            // Also try buttons containing "keyboard" in their label
            if !switched {
                let keyboardButtons = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'keyboard'"))
                for i in 0..<keyboardButtons.count {
                    let button = keyboardButtons.element(boundBy: i)
                    if button.exists {
                        button.tap()
                        sleep(2)
                        if app.buttons["k"].exists {
                            switched = true
                            break
                        }
                        // Check for picker
                        if app.buttons["Shiin IME"].exists {
                            app.buttons["Shiin IME"].tap()
                            switched = true
                            sleep(2)
                            break
                        }
                    }
                }
            }

            sleep(2)
        }

        // MARK: - Step 4: Type "ktk" on the Shiin IME keyboard

        // Verify we're on the Shiin keyboard
        let kBtn = app.buttons["k"]
        let tBtn = app.buttons["t"]

        XCTAssertTrue(kBtn.exists, "Shiin IME keyboard 'k' button should exist")
        XCTAssertTrue(tBtn.exists, "Shiin IME keyboard 't' button should exist")

        // Tap k → t → k with delays for visibility
        kBtn.tap()
        sleep(1)
        tBtn.tap()
        sleep(1)
        kBtn.tap()
        sleep(3) // Wait for CoreML inference + AzooKey conversion

        // MARK: - Step 5: Select the "帰宅" candidate

        sleep(2) // Extra wait for conversion

        // Try to find and tap the "帰宅" candidate
        let kitakuButton = app.buttons["帰宅"]
        if kitakuButton.exists {
            kitakuButton.tap()
            sleep(2)
        } else {
            // Fallback: look for any candidate button in the candidate bar
            // Candidates are UIButton with system font, appear at top of keyboard
            let candidatePred = NSPredicate(format: "label CONTAINS[c] '帰' OR label CONTAINS[c] 'き' OR label CONTAINS[c] 'カ'")
            let candidates = app.buttons.matching(candidatePred)
            if candidates.count > 0 {
                candidates.firstMatch.tap()
                sleep(2)
            } else {
                // Last resort: tap the first button that's not a letter key
                // (candidate buttons don't have single-letter labels)
                let allButtons = app.buttons
                for i in 0..<allButtons.count {
                    let btn = allButtons.element(boundBy: i)
                    if btn.exists, let label = btn.label as String? {
                        // Skip letter keys and special keys
                        if label.count > 1 && !["space", "return", "⌫", "🌐"].contains(label) {
                            btn.tap()
                            sleep(2)
                            break
                        }
                    }
                }
            }
        }

        sleep(3)
    }
}
