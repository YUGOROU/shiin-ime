import XCTest

final class DemoRecordingUITests: XCTestCase {

    func testRecordDemo() {
        let app = XCUIApplication()

        // MARK: - Step 1: Launch the demo app
        print("[Demo] Launching app...")
        app.launch()
        sleep(3)

        // MARK: - Step 2: Tap the text field to bring up keyboard
        print("[Demo] Looking for text field...")
        let textField = app.textFields["demoTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 10), "Text field should exist")
        print("[Demo] Tapping text field...")
        textField.tap()
        sleep(3)

        // MARK: - Step 3: Dump current UI state for debugging
        print("[Demo] Dumping UI hierarchy...")
        let buttons = app.buttons.allElementsBoundByIndex
        print("[Demo] Found \(buttons.count) buttons:")
        for (index, button) in buttons.enumerated() {
            print("[Demo]   [\(index)] label='\(button.label)' id='\(button.identifier)' exists=\(button.exists)")
        }

        // MARK: - Step 4: Check if Shiin keyboard is active
        let kButton = app.buttons["k"]
        print("[Demo] 'k' button exists: \(kButton.exists)")

        if !kButton.exists {
            print("[Demo] Shiin keyboard not active. Trying to switch...")
            let possibleLabels = ["Next keyboard", "Next Keyboard", "keyboard", "Globe", "🌐", "Earth", "Emoji"]
            for label in possibleLabels {
                let button = app.buttons[label]
                if button.exists {
                    print("[Demo] Found globe button with label: \(label)")
                    button.tap()
                    sleep(2)

                    let shiinOption = app.buttons["Shiin IME"]
                    if shiinOption.exists {
                        print("[Demo] Found Shiin IME in picker, tapping...")
                        shiinOption.tap()
                        sleep(2)
                        break
                    }

                    if app.buttons["k"].exists {
                        print("[Demo] 'k' button now exists after tap")
                        break
                    }
                }
            }
        }

        sleep(2)

        // MARK: - Step 5: Dump UI again after switching
        print("[Demo] Post-switch UI dump:")
        let buttons2 = app.buttons.allElementsBoundByIndex
        print("[Demo] Found \(buttons2.count) buttons:")
        for (index, button) in buttons2.enumerated() {
            print("[Demo]   [\(index)] label='\(button.label)' exists=\(button.exists)")
        }

        // MARK: - Step 6: Type "ktk"
        let kBtn = app.buttons["k"]
        let tBtn = app.buttons["t"]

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
        sleep(3)

        // MARK: - Step 7: Dump candidates
        print("[Demo] Looking for candidates...")
        let buttons3 = app.buttons.allElementsBoundByIndex
        print("[Demo] Found \(buttons3.count) buttons after typing:")
        for (index, button) in buttons3.enumerated() {
            print("[Demo]   [\(index)] label='\(button.label)' exists=\(button.exists)")
        }

        // MARK: - Step 8: Select candidate
        let kitakuButton = app.buttons["帰宅"]
        if kitakuButton.exists {
            print("[Demo] Found 帰宅 candidate, tapping...")
            kitakuButton.tap()
            sleep(2)
        } else {
            print("[Demo] 帰宅 not found, looking for any candidate...")
            for button in buttons3 {
                if button.exists && button.label.count > 1 && !["space", "return", "⌫", "🌐"].contains(button.label) {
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
}
