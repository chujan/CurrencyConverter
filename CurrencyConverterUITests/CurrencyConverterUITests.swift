//
//  CurrencyConverterUITests.swift
//  CurrencyConverterUITests
//
//  Created by Jennifer Chukwuemeka on 04/08/2025.
//

import XCTest

final class CurrencyConverterUITests: XCTestCase {

    
    let app = XCUIApplication()

       override func setUp() {
           continueAfterFailure = false
           app.launch()
       }

       func testConvertButton() {
           let convertButton = app.buttons["ConvertButtonAccessibilityIdentifier"]
           XCTAssertTrue(convertButton.exists)

           convertButton.tap()

           
           let spinner = app.activityIndicators.firstMatch
           XCTAssertTrue(spinner.exists)

                     
           let exists = NSPredicate(format: "exists == false")
           expectation(for: exists, evaluatedWith: spinner, handler: nil)
           waitForExpectations(timeout: 15)
       }
}
