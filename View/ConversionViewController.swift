//
//  ConversionViewController.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 04/08/2025.

//

import UIKit
import RealmSwift
import SwiftyJSON
import PromiseKit
import DGCharts
import Charts

/// View controller that handles currency conversion between base and quote currencies.
/// Supports selection of currencies, fetching and caching exchange rates, and displaying conversions.
class ConversionViewController: UIViewController, UITextFieldDelegate {
   
    /// Flag to indicate whether user is selecting the base currency (`true`) or quote currency (`false`)
    var isSelectingBase = true
    
    /// List of supported currencies with currency code, country name, and associated flag image name
    let currencyCode = [
        CurrencyCode(currencyCode: "USD", countryName: "United States Dollar", imageName: "united-states"),
        CurrencyCode(currencyCode: "NGN", countryName: "Nigerian Naira", imageName: "nigeria"),
        CurrencyCode(currencyCode: "EUR", countryName: "Euro", imageName: "european-union")
    ]
    
    /// UILabel connected from storyboard (purpose not explicitly used here)
    @IBOutlet weak var currencyLabel: UILabel!
    
    /// UILabel connected from storyboard (purpose not explicitly used here)
    @IBOutlet weak var calculatorLabel: UILabel!
    
    /// UITextField for user to enter base amount to convert from
    @IBOutlet weak var initialTextfield: UITextField! // base amount
    
    /// UITextField that shows calculated converted amount
    @IBOutlet weak var calculated: UITextField!       // quote amount
    
    /// UIImageView that shows the arrow between base and quote currency selectors
    @IBOutlet weak var arrowImage: UIImageView!
    
    /// UITextField to select base currency
    @IBOutlet weak var baseCurrency: UITextField!
    
    /// UITextField to select quote currency
    @IBOutlet weak var quoteCurrency: UITextField!
    
    /// Currently selected base currency
    private var baseSelected: CurrencyCode!
    
    /// Currently selected quote currency
    private var quoteSelected: CurrencyCode!
    
    /// JSON data holding latest exchange rates fetched from API
    private var latestFixerJSON: JSON?
    
    /// Flag to indicate if a text change is programmatic to avoid triggering recursive conversions
    private var isProgrammaticChange = false
    
    /// Called after the controller's view is loaded into memory
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Initialize base and quote selected currencies with defaults
        baseSelected = currencyCode.first { $0.currencyCode == "USD" } ?? currencyCode[0]
        quoteSelected = currencyCode.first { $0.currencyCode == "NGN" } ?? currencyCode[1]
        
        setupUI()
        loadCachedRates()
        setupTextFieldDelegates()
        updateCurrencyView(baseCurrency, with: baseSelected)
        updateCurrencyView(quoteCurrency, with: quoteSelected)
        
        arrowImage.image = UIImage(named: "right-and-left")
        arrowImage.contentMode = .scaleAspectFit
        arrowImage.clipsToBounds = true
        arrowImage.translatesAutoresizingMaskIntoConstraints = false
        
        baseCurrency.translatesAutoresizingMaskIntoConstraints = false
        quoteCurrency.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Base currency (left)
            baseCurrency.topAnchor.constraint(equalTo: calculated.bottomAnchor, constant: 30),
            baseCurrency.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            baseCurrency.heightAnchor.constraint(equalToConstant: 44),

            // Arrow (center)
            arrowImage.leadingAnchor.constraint(equalTo: baseCurrency.trailingAnchor, constant: 8),
            arrowImage.centerYAnchor.constraint(equalTo: baseCurrency.centerYAnchor),
            arrowImage.widthAnchor.constraint(equalToConstant: 24),
            arrowImage.heightAnchor.constraint(equalToConstant: 24),

            // Quote currency (right)
            quoteCurrency.leadingAnchor.constraint(equalTo: arrowImage.trailingAnchor, constant: 6),
            quoteCurrency.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            quoteCurrency.centerYAnchor.constraint(equalTo: baseCurrency.centerYAnchor),
            quoteCurrency.heightAnchor.constraint(equalToConstant: 44),

            // Make both textfields equal width
            baseCurrency.widthAnchor.constraint(equalTo: quoteCurrency.widthAnchor)
        ])

        // Setup right accessory views for currency selectors and amount fields
        setupRightView(for: baseCurrency, currency: baseSelected, chevronTag: 1)
        setupRightView(for: quoteCurrency, currency: quoteSelected, chevronTag: 2)
        setAmountTextFieldRightView(initialTextfield, currency: baseSelected)
        setAmountTextFieldRightView(calculated, currency: quoteSelected)
    }
    
    /// Updates the right accessory views for amount text fields to reflect current currencies
    func updateAmountTextFieldCurrency() {
        setAmountTextFieldRightView(initialTextfield, currency: baseSelected)
        setAmountTextFieldRightView(calculated, currency: quoteSelected)
    }

    /// Performs initial UI setup such as arrow image and currency selector right views
    private func setupUI() {
        arrowImage.image = UIImage(named: "right-and-left")
        arrowImage.contentMode = .scaleAspectFit
        arrowImage.clipsToBounds = true
        
        // Setup chevron and flag images for currency selectors
        setupRightView(for: baseCurrency, currency: baseSelected, chevronTag: 1)
        setupRightView(for: quoteCurrency, currency: quoteSelected, chevronTag: 2)
    }
    
    /// Assigns delegates and keyboard types for the amount input fields and adds editing changed targets
    private func setupTextFieldDelegates() {
        initialTextfield.delegate = self
        calculated.delegate = self
        initialTextfield.keyboardType = .decimalPad
        calculated.keyboardType = .decimalPad
        
        initialTextfield.addTarget(self, action: #selector(baseAmountChanged(_:)), for: .editingChanged)
        calculated.addTarget(self, action: #selector(quoteAmountChanged(_:)), for: .editingChanged)
    }
    
    /// Configures the right accessory view of a currency selector UITextField to include a flag image, currency code label, and a chevron button
    /// - Parameters:
    ///   - textField: UITextField to configure
    ///   - currency: CurrencyCode object representing the currency
    ///   - chevronTag: Integer tag to distinguish which selector (base or quote) triggers the action
    private func setupRightView(for textField: UITextField, currency: CurrencyCode?, chevronTag: Int) {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 24))
        
        // Flag image
        let flagImageView = UIImageView(image: UIImage(named: currency?.imageName ?? ""))
        flagImageView.contentMode = .scaleAspectFit
        flagImageView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(flagImageView)
        
        // Currency code label
        let currencyLabel = UILabel()
        currencyLabel.text = currency?.currencyCode ?? ""
        currencyLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        currencyLabel.textColor = .label
        currencyLabel.textAlignment = .center
        currencyLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(currencyLabel)
        
        // Chevron button
        let chevronButton = UIButton(type: .system)
        chevronButton.setImage(UIImage(named: "down_greys"), for: .normal)
        chevronButton.tintColor = .gray
        chevronButton.imageView?.contentMode = .scaleAspectFit
        chevronButton.translatesAutoresizingMaskIntoConstraints = false
        chevronButton.tag = chevronTag
        chevronButton.widthAnchor.constraint(equalToConstant: 20).isActive = true
        chevronButton.heightAnchor.constraint(equalToConstant: 20).isActive = true
        chevronButton.addTarget(self, action: #selector(chevronTapped(_:)), for: .touchUpInside)
        container.addSubview(chevronButton)
        
        // Layout constraints for subviews in container
        NSLayoutConstraint.activate([
            flagImageView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            flagImageView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            flagImageView.widthAnchor.constraint(equalToConstant: 24),
            flagImageView.heightAnchor.constraint(equalToConstant: 16),
            
            chevronButton.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
            chevronButton.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            currencyLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            currencyLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        textField.rightView = container
        textField.rightViewMode = .always
    }
    
    /// Loads cached exchange rates from Realm database and sets the latestFixerJSON property
    private func loadCachedRates() {
        let realm = try! Realm()
        if let cached = realm.object(ofType: RateRealm.self, forPrimaryKey: "EUR") {
            let j = try? JSON(parseJSON: cached.ratesJSON)
            if let json = j {
                latestFixerJSON = json
            }
        }
    }
    
    /// Called when a chevron button in currency selector right view is tapped
    /// Opens the currency selection view controller to pick a currency
    /// - Parameter sender: UIButton that was tapped
    @objc func chevronTapped(_ sender: UIButton) {
        isSelectingBase = (sender.tag == 1)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let currencyVC = storyboard.instantiateViewController(withIdentifier: "CurrencySelectionViewController") as? CurrencySelectionViewController else {
            return
        }
        currencyVC.currencies = currencyCode
        currencyVC.didSelectCurrency = { [weak self] selected in
            guard let self = self else { return }
            if self.isSelectingBase {
                self.baseSelected = selected
                self.updateCurrencyView(self.baseCurrency, with: selected)
            } else {
                self.quoteSelected = selected
                self.updateCurrencyView(self.quoteCurrency, with: selected)
            }
            self.updateAmountTextFieldCurrency()
            if self.latestFixerJSON != nil {
                self.performConversionFromBase()
            } else {
                self.fetchRatesAndConvert()
            }
        }
        if let sheet = currencyVC.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
        }
        present(currencyVC, animated: true)
    }
    
    /// Updates the right view of the given UITextField to display the flag and currency code of the specified currency
    /// - Parameters:
    ///   - textField: The UITextField to update
    ///   - currency: CurrencyCode object to display
    func updateCurrencyView(_ textField: UITextField?, with currency: CurrencyCode) {
        guard let textField = textField,
              let rightView = textField.rightView else { return }
        if let imageView = rightView.subviews.compactMap({ $0 as? UIImageView }).first {
            imageView.image = UIImage(named: currency.imageName)
        }
        if let label = rightView.subviews.compactMap({ $0 as? UILabel }).first {
            label.text = currency.currencyCode
        }
    }
    
    /// Sets the right view of an amount UITextField to display the currency code as a label
    /// - Parameters:
    ///   - textField: UITextField to update
    ///   - currency: CurrencyCode whose code should be shown
    private func setAmountTextFieldRightView(_ textField: UITextField, currency: CurrencyCode) {
        let codeLabel = UILabel()
        codeLabel.text = currency.currencyCode
        codeLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        codeLabel.textColor = .secondaryLabel
        codeLabel.sizeToFit()
        
        let containerWidth = codeLabel.frame.width + 8 // padding
        let container = UIView(frame: CGRect(x: 0, y: 0, width: containerWidth, height: 44))
        container.isUserInteractionEnabled = false
        
        codeLabel.frame = CGRect(x: -4, y: 0, width: containerWidth, height: 44)
        codeLabel.textAlignment = .right
        container.addSubview(codeLabel)
        
        textField.rightView = container
        textField.rightViewMode = .always
        
        textField.setNeedsLayout()
        textField.layoutIfNeeded()
    }

    /// Parses an array of JSON objects containing historical exchange rates into chart data entries
    /// - Parameters:
    ///   - jsonArray: Array of JSON objects representing daily rates
    ///   - symbol1: Base currency symbol
    ///   - symbol2: Quote currency symbol
    /// - Returns: Array of ChartDataEntry objects representing exchange rates over time
    func parseHistoricalRates(_ jsonArray: [JSON], symbol1: String, symbol2: String) -> [ChartDataEntry] {
        var entries: [ChartDataEntry] = []

        for (index, json) in jsonArray.enumerated() {
            let rates = json["rates"]
            let val1 = rates[symbol1].doubleValue
            let val2 = rates[symbol2].doubleValue
            guard val1 != 0 else { continue }
            let rate = val2 / val1
            entries.append(ChartDataEntry(x: Double(index + 1), y: rate))
        }
        
        return entries
    }

    /// Action triggered by tapping the convert button.
    /// Fetches historical rates, parses them, and presents a chart showing the conversion trend.
    /// - Parameter sender: UIButton tapped
    @IBAction func convertButton(_ sender: UIButton) {
        let symbols = [baseSelected.currencyCode, quoteSelected.currencyCode]

        let spinner = UIActivityIndicatorView(style: .large)
        spinner.center = view.center
        spinner.startAnimating()
        view.addSubview(spinner)

        let dates = NetworkManager.shared.generateLast30Dates()

        NetworkManager.shared.fetchHistoricalRatesWithDelay(dates: dates, symbols: symbols).done { jsonArray in
            spinner.stopAnimating()
            spinner.removeFromSuperview()

            let entries = self.parseHistoricalRates(jsonArray,
                                                    symbol1: self.baseSelected.currencyCode,
                                                    symbol2: self.quoteSelected.currencyCode)

            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let chartVC = storyboard.instantiateViewController(withIdentifier: "ChartViewController") as? ChartViewController {
                chartVC.chartData = entries
                chartVC.dateLabels = dates
                chartVC.modalPresentationStyle = .pageSheet
                if let sheet = chartVC.sheetPresentationController {
                    sheet.detents = [.medium(), .large()]
                }
                self.present(chartVC, animated: true)
            }
        }.catch { error in
            spinner.stopAnimating()
            spinner.removeFromSuperview()
            self.presentAlert(title: "Error", message: error.localizedDescription)
        }
    }
    
    /// Fetches the latest exchange rates from network, caches them, and performs the conversion
    private func fetchRatesAndConvert() {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.center = view.center
        spinner.startAnimating()
        view.addSubview(spinner)
        
        let symbols = Set([baseSelected.currencyCode, quoteSelected.currencyCode, "EUR"]).map { $0 }
        firstly {
            NetworkManager.shared.fetchLatestRates(base: "EUR", symbols: symbols)
        }.done { json in
            self.latestFixerJSON = json
            self.cacheFixerJSON(json)
            self.performConversionFromBase()
        }.catch { err in
            self.presentAlert(title: "Network error", message: "\(err.localizedDescription)\nUsing cached rates if available.")
            self.performConversionFromBase()
        }.finally {
            spinner.stopAnimating()
            spinner.removeFromSuperview()
        }
    }
    
    /// Saves the fetched exchange rates JSON to Realm database for caching
    /// - Parameter json: JSON containing latest exchange rates
    private func cacheFixerJSON(_ json: JSON) {
        let realm = try! Realm()
        let rr = RateRealm()
        rr.base = "EUR"
        rr.timestamp = Date()
        rr.ratesJSON = json.rawString() ?? ""
        try? realm.write {
            realm.add(rr, update: .all)
        }
    }
    
    /// Converts the base amount to quote currency amount using the latest exchange rates
    private func performConversionFromBase() {
        guard let baseText = initialTextfield.text, let baseValue = Double(baseText) else {
            setCalculatedText(nil)
            return
        }
        guard let json = latestFixerJSON else {
            fetchRatesAndConvert()
            return
        }
        let rates = json["rates"]
        let eurToBase = rates[baseSelected.currencyCode].double
        let eurToQuote = rates[quoteSelected.currencyCode].double
        if let eurToBase = eurToBase, let eurToQuote = eurToQuote, eurToBase > 0 {
            let baseToQuote = eurToQuote / eurToBase
            let converted = baseValue * baseToQuote
            setCalculatedText(converted)
        }
    }
    
    /// Converts the quote currency amount back to base currency using latest exchange rates
    private func performConversionFromQuote() {
        guard let quoteText = calculated.text, let quoteValue = Double(quoteText) else {
            setInitialText(nil)
            return
        }
        guard let json = latestFixerJSON else {
            fetchRatesAndConvert()
            return
        }
        let rates = json["rates"]
        let eurToBase = rates[baseSelected.currencyCode].double
        let eurToQuote = rates[quoteSelected.currencyCode].double
        if let eurToBase = eurToBase, let eurToQuote = eurToQuote, eurToQuote > 0 {
            let quoteToBase = eurToBase / eurToQuote
            let converted = quoteValue * quoteToBase
            setInitialText(converted)
        }
    }
    
    /// Updates the calculated UITextField text with formatted value or clears it
    /// - Parameter value: Optional Double value to display
    private func setCalculatedText(_ value: Double?) {
        isProgrammaticChange = true
        calculated.text = value != nil ? String(format: "%.4f", value!) : ""
        isProgrammaticChange = false
    }
    
    /// Updates the initial UITextField text with formatted value or clears it
    /// - Parameter value: Optional Double value to display
    private func setInitialText(_ value: Double?) {
        isProgrammaticChange = true
        initialTextfield.text = value != nil ? String(format: "%.4f", value!) : ""
        isProgrammaticChange = false
    }
    
    /// Presents a simple alert with OK button
    /// - Parameters:
    ///   - title: Alert title
    ///   - message: Alert message body
    private func presentAlert(title: String, message: String) {
        let ac = UIAlertController(title: title, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
    }
    
    /// Dismisses keyboard when the user taps outside text fields
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }
    
    // MARK: - Live typing behavior
    
    /// Called when base amount textfield text changes during user input
    /// - Parameter tf: UITextField triggering the event
    @objc private func baseAmountChanged(_ tf: UITextField) {
        if isProgrammaticChange { return }
        if latestFixerJSON != nil {
            performConversionFromBase()
        } else {
            fetchRatesAndConvert()
        }
    }
    
    /// Called when quote amount textfield text changes during user input
    /// - Parameter tf: UITextField triggering the event
    @objc private func quoteAmountChanged(_ tf: UITextField) {
        if isProgrammaticChange { return }
        if latestFixerJSON != nil {
            performConversionFromQuote()
        } else {
            fetchRatesAndConvert()
        }
    }
    
    // MARK: - UITextFieldDelegate
    
    /// Restricts text field input to digits and decimal point only
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let allowed = CharacterSet(charactersIn: "0123456789.")
        return string.rangeOfCharacter(from: allowed.inverted) == nil
    }
    
    /// Selects all text when text field editing begins
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.selectAll(nil)
    }
}
