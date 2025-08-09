//
//  RateRealm.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 08/08/2025.
//

import Foundation
import RealmSwift

/// Realm model to store currency exchange rates data locally.
/// - Stores the base currency, timestamp, and JSON string of rates.
class RateRealm: Object {
    
    /// The base currency code for the rates (e.g., "EUR").
    @objc dynamic var base: String = ""
    
    /// The timestamp indicating when the rates were fetched.
    @objc dynamic var timestamp: Date = Date()
    
    /// JSON string representing the exchange rates dictionary.
    /// Stored as a string to persist complex data.
    @objc dynamic var ratesJSON: String = ""
    
    /// Defines the primary key for the Realm object.
    /// Using `base` currency code as the unique identifier.
    override static func primaryKey() -> String? {
        return "base"
    }
}
