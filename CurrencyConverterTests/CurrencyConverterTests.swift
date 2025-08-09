//
//  CurrencyConverterTests.swift
//  CurrencyConverterTests
//
//  Created by Jennifer Chukwuemeka on 04/08/2025.
//

import XCTest
@testable import CurrencyConverter

final class NetworkManagerTests: XCTestCase {
    
    func testFetchLatestRatesReturnsSuccess() {
        let expectation = self.expectation(description: "Fetch latest rates")
        
        NetworkManager.shared.fetchLatestRates(base: "EUR", symbols: ["USD", "NGN"]).done { json in
            XCTAssertTrue(json["success"].boolValue, "API did not return success")
            expectation.fulfill()
        }.catch { error in
            XCTFail("Failed to fetch latest rates: \(error)")
        }
        
        waitForExpectations(timeout: 10)
    }
}
