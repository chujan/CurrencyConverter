//
//  CurrencyViewModel.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 09/08/2025.
//

import Foundation
import PromiseKit
import SwiftyJSON

class CurrencyViewModel {
    // MARK: - Outputs (bindable)
    var latestRatesUpdated: ((Swift.Result<JSON, Error>) -> Void)?
    var historicalRatesUpdated: ((Swift.Result<[JSON], Error>) -> Void)?
    
    // MARK: - Inputs
    func fetchLatestRates(base: String, symbols: [String]) {
        NetworkManager.shared.fetchLatestRates(base: base, symbols: symbols).done { json in
            self.latestRatesUpdated?(.success(json))
        }.catch { error in
            self.latestRatesUpdated?(.failure(error))
        }
    }
    
    func fetchHistoricalRates(dates: [String], symbols: [String]) {
        NetworkManager.shared.fetchHistoricalRatesWithDelay(dates: dates, symbols: symbols).done { jsonArray in
            self.historicalRatesUpdated?(.success(jsonArray))
        }.catch { error in
            self.historicalRatesUpdated?(.failure(error))
        }
    }
}
