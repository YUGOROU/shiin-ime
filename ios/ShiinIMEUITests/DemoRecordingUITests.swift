import XCTest

final class DemoRecordingUITests: XCTestCase {

    /// Records a demo of the Shiin IME keyboard:
    /// 1. Enables the Shiin IME keyboard in Settings
    /// 2. Opens the demo app and taps the text field
    /// 3. Switches to Shiin IME keyboard via globe icon
    /// 4. Types "ktk" (consonants)
    /// 5. Selects the "帰宅" candidate
    func testRecordDemo() {
        let app = XCUIApplication()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")

        // MARK: - Step 1: Enable Shiin IME keyboard in Settings

        settings.launch()
        sleep(2)

        // Navigate: General → Keyboard → Keyboards → Add New Keyboard → Shiin IME
        // iOS 18+: Settings uses a table view
        let tablesQuery = settings.tables

        // Tap "General"
        let generalCell = tablesQuery.cells.containing(.staticText, identifier: "General").element
        if generalCell.exists {
            generalCell.tap()
        } else {
            settings.staticTexts["General"].tap()
        }
        sleep(1)

        // Tap "Keyboard"
        let keyboardCell = tablesQuery.cells.containing(.staticText, identifier: "Keyboard").element
        if keyboardCell.exists {
            keyboardCell.tap()
        } else {
            settings.staticTexts["Keyboard"].tap()
        }
        sleep(1)

        // Tap "Keyboards"
        let keyboardsCell = tablesQuery.cells.containing(.staticText, identifier: "Keyboards").element
        if keyboardsCell.exists {
            keyboardsCell.tap()
        } else {
            settings.staticTexts["Keyboards"].tap()
        }
        sleep(1)

        // Tap "Add New Keyboard..."
        let addKeyboardCell = tablesQuery.cells.containing(.staticText, identifier: "Add New Keyboard...").element
        if addKeyboardCell.exists {
            addKeyboardCell.tap()
        } else {
            settings.staticTexts["Add New Keyboard..."].tap()
        }
        sleep(1)

        // Find and tap "Shiin IME" in the third-party keyboards section
        // It may be under a " DEVELOPER" or third-party section
        let shiinCell = tablesQuery.cells.containing(.staticText, identifier: "Shiin IME").element
        if shiinCell.exists {
            shiinCell.tap()
        } else {
            // Try scrolling to find it
            tablesQuery.element.swipeUp()
            sleep(1)
            settings.staticTexts["Shiin IME"].tap()
        }
        sleep(1)

        // MARK: - Step 2: Return to home and launch demo app

        // Go back to Settings main screen, then home
        // Press the back button multiple times or use home indicator
        // On simulator, we can use the home button equivalent
        sleep(1)

        // Terminate settings and launch our app
        settings.terminate()
        sleep(1)

        app.launch()
        sleep(2)

        // MARK: - Step 3: Tap the text field to bring up keyboard

        let textField = app.textFields["demoTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5), "Text field should exist")
        textField.tap()
        sleep(2)

        // MARK: - Step 4: Switch to Shiin IME keyboard via globe icon

        // The globe icon (next keyboard) is on the system keyboard.
        // We need to find and tap it to switch to Shiin IME.
        // On iOS, the globe/emoji key is at the bottom-left of the keyboard.
        //
        // Try to find the "Next keyboard" button (accessibility label)
        let nextKeyboardButton = app.buttons["Next keyboard"]
        if nextKeyboardButton.exists {
            // Tap and hold to show keyboard picker, or tap to cycle
            nextKeyboardButton.tap()
            sleep(1)

            // If a picker appeared, select Shiin IME
            let shiinKeyboardOption = app.buttons["Shiin IME"]
            if shiinKeyboardOption.exists {
                shiinKeyboardOption.tap()
                sleep(1)
            }
        } else {
            // Fallback: try pressing and holding the globe icon area
            // The globe is typically at the bottom-left of the keyboard
            // We'll try to find it by its accessibility label
            let globeButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'keyboard' OR label CONTAINS[c] 'globe' OR label CONTAINS[c] '🌐'")).firstMatch
            if globeButton.exists {
                globeButton.tap()
                sleep(1)
            }
        }

        sleep(1)

        // MARK: - Step 5: Type "ktk" on the Shiin IME keyboard

        // The Shiin IME keyboard has buttons labeled "k", "t", etc.
        // Tap k → t → k with small delays for visibility
        let kButton = app.buttons["k"]
        let tButton = app.buttons["t"]

        if kButton.exists {
            kButton.tap()
            sleep(1)
        }
        if tButton.exists {
            tButton.tap()
            sleep(1)
        }
        if kButton.exists {
            kButton.tap()
            sleep(2) // Wait for inference + conversion
        }

        // MARK: - Step 6: Select the "帰宅" candidate

        // The candidate bar shows conversion candidates as buttons
        // Look for "帰宅" or the first candidate button
        sleep(2) // Extra wait for CoreML inference + AzooKey conversion

        let kitakuButton = app.buttons["帰宅"]
        if kitakuButton.exists {
            kitakuButton.tap()
            sleep(2)
        } else {
            // Fallback: tap the first button in the candidate bar area
            // Candidates appear at the top of the keyboard
            let candidateButtons = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] '帰' OR label CONTAINS[c] 'き'"))
            if candidateButtons.count > 0 {
                candidateButtons.firstMatch.tap()
                sleep(2)
            }
        }

        sleep(2)
    }
}
