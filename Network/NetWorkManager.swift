//
//  NetWorkManager.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 08/08/2025.
//

import Foundation
import Alamofire
import PromiseKit
import SwiftyJSON

/// Enum representing network-related errors for the Fixer.io API
enum NetworkError: Error {
    /// Response data is invalid or cannot be parsed
    case invalidResponse
    /// Fixer API returned an error with associated message
    case fixerError(String)
}

/// Singleton class responsible for handling all network requests related to currency rates using Fixer.io API
final class NetworkManager {
    
    /// Shared singleton instance
    static let shared = NetworkManager()
    
    /// Private initializer to enforce singleton usage
    private init() {}
    
    /// Fixer.io API key - replace with your actual API key or load securely
    private let fixerApiKey = "da7e2e0dcffbaac0e90d118ca60f9b28" // <- replace
    
    /// Fetches the latest currency exchange rates from Fixer.io.
    /// - Parameters:
    ///   - base: The base currency code (e.g., "EUR").
    ///   - symbols: Array of target currency codes to fetch rates for (e.g., ["USD", "NGN"]).
    /// - Returns: A `Promise` that fulfills with a `JSON` object containing the rates or rejects with an error.
    ///
    /// - Note: Free tier Fixer.io API returns EUR as base currency regardless of the `base` parameter.
    ///         Client-side computation might be needed to convert rates if base is other than EUR.
    func fetchLatestRates(base: String, symbols: [String]) -> Promise<JSON> {
        return Promise { seal in
            let url = "https://data.fixer.io/api/latest"
            var params: [String: Any] = ["access_key": fixerApiKey]
            if !symbols.isEmpty {
                params["symbols"] = symbols.joined(separator: ",")
            }
            // Make a GET request to Fixer.io latest endpoint
            AF.request(url, method: .get, parameters: params).validate().responseData { resp in
                switch resp.result {
                case .success(let data):
                    let json = JSON(data)
                    if json["success"].boolValue == false {
                        let msg = json["error"]["info"].string ?? "Fixer returned an error"
                        seal.reject(NetworkError.fixerError(msg))
                        return
                    }
                    seal.fulfill(json)
                case .failure(let error):
                    seal.reject(error)
                }
            }
        }
    }
    
    /// Fetches currency rates for a specific date.
    /// - Parameters:
    ///   - date: The date string in "yyyy-MM-dd" format.
    ///   - symbols: Array of target currency codes.
    /// - Returns: A `Promise` that fulfills with a `JSON` object for the given date's rates or rejects with an error.
    func fetchRates(for date: String, symbols: [String]) -> Promise<JSON> {
        let url = "https://data.fixer.io/api/\(date)"
        let params: [String: Any] = [
            "access_key": fixerApiKey,
            "symbols": symbols.joined(separator: ",")
        ]
        return Promise { seal in
            AF.request(url, method: .get, parameters: params).validate().responseData { response in
                switch response.result {
                case .success(let data):
                    let json = JSON(data)
                    if json["success"].boolValue == false {
                        let msg = json["error"]["info"].string ?? "Fixer returned an error"
                        seal.reject(NetworkError.fixerError(msg))
                        return
                    }
                    seal.fulfill(json)
                case .failure(let error):
                    seal.reject(error)
                }
            }
        }
    }
    
    /// Returns a Promise that fulfills after a given delay.
    /// - Parameter interval: The delay interval in seconds.
    /// - Returns: A `Promise<Void>` fulfilled after the delay.
    func delay(_ interval: TimeInterval) -> Promise<Void> {
        return Promise { seal in
            DispatchQueue.main.asyncAfter(deadline: .now() + interval) {
                seal.fulfill(())
            }
        }
    }
    
    /// Fetches historical currency rates for multiple dates with a delay between each request to avoid rate limiting.
    /// - Parameters:
    ///   - dates: Array of date strings (format: "yyyy-MM-dd") for which rates are fetched.
    ///   - symbols: Array of target currency codes.
    /// - Returns: A `Promise` that fulfills with an array of `JSON` responses or rejects with an error.
    ///
    /// - Note: Introduces a 1.5 second delay between each request to respect API rate limits.
    func fetchHistoricalRatesWithDelay(dates: [String], symbols: [String]) -> Promise<[JSON]> {
        var results: [JSON] = []
        var promise = Promise.value(())

        for date in dates {
            promise = promise.then { _ -> Promise<Void> in
                return self.fetchRates(for: date, symbols: symbols).done { json in
                    results.append(json)
                }.asVoid().then {
                    self.delay(1.5)
                }
            }
        }

        return promise.map { results }
    }
    
    /// Generates an array of date strings representing the last 30 days including today.
    /// - Returns: Array of date strings formatted as "yyyy-MM-dd".
    func generateLast30Dates() -> [String] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let endDate = Date()
        guard let startDate = Calendar.current.date(byAdding: .day, value: -29, to: endDate) else {
            return []
        }

        var dates: [String] = []
        for i in 0..<30 {
            if let date = Calendar.current.date(byAdding: .day, value: i, to: startDate) {
                dates.append(dateFormatter.string(from: date))
            }
        }
        return dates
    }
}
