import XCTest

final class DemoRecordingUITests: XCTestCase {

    func testRecordDemo() {
        let app = XCUIApplication()
        app.launch()
        sleep(3)

        // Step 1: Tap "デモを試す" button
        print("[Demo] Looking for demo button...")
        let demoButton = app.buttons["demoButton"]
        XCTAssertTrue(demoButton.waitForExistence(timeout: 10), "Demo button should exist")
        print("[Demo] Tapping demo button...")
        demoButton.tap()
        sleep(3)

        // Step 2: Verify keyboard is shown
        dumpUI(app: app, tag: "after-demo-open")

        // Step 3: Type "ktk"
        let kButton = app.buttons["key_k"]
        let tButton = app.buttons["key_t"]

        XCTAssertTrue(kButton.waitForExistence(timeout: 5), "k key should exist")
        XCTAssertTrue(tButton.waitForExistence(timeout: 5), "t key should exist")

        print("[Demo] Typing k...")
        kButton.tap()
        sleep(1)
        print("[Demo] Typing t...")
        tButton.tap()
        sleep(1)
        print("[Demo] Typing k...")
        kButton.tap()
        sleep(4)

        // Step 4: Dump candidates
        dumpUI(app: app, tag: "after-typing-ktk")

        // Step 5: Find and tap a candidate (prefer 帰宅, fallback to first multi-char)
        let kitakuButton = app.buttons["candidate_帰宅"]
        if kitakuButton.exists {
            print("[Demo] Found 帰宅 candidate, tapping...")
            kitakuButton.tap()
        } else {
            print("[Demo] 帰宅 not found, looking for any candidate...")
            let buttons = app.buttons.allElementsBoundByIndex
            for button in buttons {
                let id = button.identifier
                if button.exists && id.hasPrefix("candidate_") {
                    print("[Demo] Tapping candidate: \(id)")
                    button.tap()
                    break
                }
            }
        }
        sleep(2)

        // Step 6: Verify output
        dumpUI(app: app, tag: "after-candidate-tap")

        let outputLabel = app.staticTexts["demoOutputLabel"]
        if outputLabel.exists {
            print("[Demo] Output label: \(outputLabel.label)")
        }

        sleep(2)
        print("[Demo] Test completed successfully")
    }

    // MARK: - Helpers

    func dumpUI(app: XCUIApplication, tag: String) {
        print("[Demo] === UI Dump: \(tag) ===")
        let buttons = app.buttons.allElementsBoundByIndex
        print("[Demo] Buttons (\(buttons.count)):")
        for (i, b) in buttons.enumerated() {
            if b.exists {
                print("[Demo]   [\(i)] id='\(b.identifier)' label='\(b.label)'")
            }
        }
        let texts = app.staticTexts.allElementsBoundByIndex
        print("[Demo] StaticTexts (\(texts.count)):")
        for (i, t) in texts.enumerated() {
            if t.exists && !t.label.isEmpty {
                print("[Demo]   [\(i)] '\(t.label)' id='\(t.identifier)'")
            }
        }
        print("[Demo] === End Dump ===")
    }
}
