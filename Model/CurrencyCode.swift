//
//  CurrencyCode.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 05/08/2025.
//

import Foundation

/// Model representing a currency with its code, country name, and associated image name.
/// Used for displaying currency information in the UI.
struct CurrencyCode {
    /// The ISO currency code, e.g., "USD"
    let currencyCode: String
    
    /// The full country or currency name, e.g., "United States Dollar"
    let countryName: String
    
    /// The name of the image asset representing the country's flag or currency icon
    let imageName: String
}
