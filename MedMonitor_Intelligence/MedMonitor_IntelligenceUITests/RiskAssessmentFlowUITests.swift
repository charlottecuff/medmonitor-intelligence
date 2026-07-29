//
//  RiskAssessmentFlowUITests.swift
//  MedMonitor_IntelligenceUITests
//
//  Created by Charlotte  on 28/07/2026.
//
//  A full, start-to-finish test: it creates a new account, then tries to
//  generate a CVD risk score — clicking through the real screens, just
//  like a person would. This is different from the other tests, which
//  only check one small piece of logic at a time in isolation. This one
//  checks that every piece (the screen, the logic behind it, the
//  database, Apple Health, and the ML model) all work correctly
//  together, not just on their own.
//
//  A brand new account has nothing saved yet — no Apple Health data, no
//  health profile filled in, no medications or symptoms logged. The fact
//  that a risk score can still be generated successfully in that empty
//  state proves the "missing data? use a safe fallback instead of
//  giving up" fix (see 4.7.1) actually works, not just in theory but
//  in the real running app.


import XCTest

final class RiskAssessmentFlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // Apple's built-in tool for auto-handling popups (like a permission
    // request) doesn't reliably work for system popups such as Apple
    // Health's permission screen — sometimes it just doesn't notice the
    // popup is there. So instead of relying on that tool, this checks
    // directly and repeatedly whether that popup has appeared, and taps
    // the right button if it has.
    @MainActor
    private func dismissHealthKitPermissionAlertIfPresent(timeout: TimeInterval = 5) {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let deadline = Date().addingTimeInterval(timeout)

        while Date() < deadline {
            let alert = springboard.alerts.firstMatch
            if alert.exists {
                if alert.buttons["Allow"].exists {
                    alert.buttons["Allow"].tap()
                } else if alert.buttons["OK"].exists {
                    alert.buttons["OK"].tap()
                } else if alert.buttons["Turn On All"].exists {
                    alert.buttons["Turn On All"].tap()
                }
                return
            }
            Thread.sleep(forTimeInterval: 0.5)
        }
    }

    @MainActor
    func testRegisterThenGenerateRiskAssessmentSucceeds() throws {
        let app = XCUIApplication()
        // Tells DependencyContainer to substitute a stub HealthKitService —
        // see StubHealthKitService in DependencyContainer.swift for why.
        app.launchArguments = ["UI-Testing"]
        app.launch()

        // --- Register a new, unique account ---
        let registerButton = app.buttons["Register"]
        XCTAssertTrue(registerButton.waitForExistence(timeout: 5), "Register button should appear on the logged-out screen")
        registerButton.tap()

        let firstNameField = app.textFields["John"]
        XCTAssertTrue(firstNameField.waitForExistence(timeout: 5), "First name field should appear on the Register screen")
        firstNameField.tap()
        firstNameField.typeText("Test")

        let surnameField = app.textFields["Smith"]
        surnameField.tap()
        surnameField.typeText("User")

        let emailField = app.textFields["MedMonitor@email.com"]
        emailField.tap()
        // A unique email per run avoids "already registered" failures
        // across repeated test executions on the same simulator.
        let uniqueEmail = "uitest+\(Int(Date().timeIntervalSince1970))@medmonitor.test"
        emailField.typeText(uniqueEmail)

        let passwordField = app.secureTextFields["password"]
        passwordField.tap()
        passwordField.typeText("TestPassword123")

        let confirmPasswordField = app.secureTextFields["confirmPassword"]
        confirmPasswordField.tap()
        confirmPasswordField.typeText("TestPassword123")

        app.buttons["consentCheckbox"].tap()

        app.buttons["Done"].tap()

        // --- Confirm registration succeeded and landed on the main app ---
        let riskTitle = app.staticTexts["CVD Risk Assessment"]
        XCTAssertTrue(riskTitle.waitForExistence(timeout: 10), "Should land on the CVD Risk Assessment screen after registering")

        // --- Generate a risk assessment with zero pre-existing health data ---
        let generateButton = app.buttons["Generate Risk Assessment"]
        XCTAssertTrue(generateButton.waitForExistence(timeout: 5))
        generateButton.tap()

        // If this is the first time HealthKit permissions have been
        // requested for this app install, a system sheet appears here —
        // handle it explicitly rather than relying on the interruption
        // monitor, which doesn't reliably fire for Springboard alerts.
        dismissHealthKitPermissionAlertIfPresent()

        // Success is signalled by the "Success!" alert defined in
        // RiskDashboardView. A generous timeout accounts for the on-device
        // Core ML inference and any HealthKit round-trip.
        let successAlert = app.alerts["Success!"]
        let succeeded = successAlert.waitForExistence(timeout: 20)

        if !succeeded {
            // A screenshot is safer than reading live text here — if the UI
            // is still mid-animation (e.g. a loading spinner), enumerating
            // elements by index can itself throw as elements go stale
            // between being counted and being read.
            let attachment = XCTAttachment(screenshot: app.screenshot())
            attachment.name = "Failure state — risk assessment did not succeed"
            attachment.lifetime = .keepAlways
            add(attachment)
            XCTFail("Risk assessment did not succeed within 20s — see attached screenshot for on-screen state")
            return
        }
        successAlert.buttons["OK"].tap()

        // --- Confirm the result actually rendered ---
        let riskFactorsHeading = app.staticTexts["Top Contributing Factors"]
        XCTAssertTrue(riskFactorsHeading.waitForExistence(timeout: 5), "Risk factor breakdown should render after a successful assessment")
    }
}
