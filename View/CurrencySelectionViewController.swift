//
//  CurrencySelectionViewController.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 06/08/2025.
//

import Foundation
import UIKit



/// View controller that presents a searchable list of currencies for user selection.
/// Implements UITableView and UISearchBar delegates to allow filtering and selection.
class CurrencySelectionViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {
    
    /// Full list of currencies available for selection
    var currencies: [CurrencyCode] = []
    
    /// Filtered list of currencies matching the current search query
    var filteredCurrencies: [CurrencyCode] = []
    
    /// Callback closure triggered when a currency is selected, passing the selected CurrencyCode
    var didSelectCurrency: ((CurrencyCode) -> Void)?
    
    /// UISearchBar for filtering currencies by code or country name
    @IBOutlet weak var searchBar: UISearchBar!
    
    /// UITableView displaying the list of currencies
    @IBOutlet weak var tableView: UITableView!
    
    /// Called after the controller's view is loaded into memory
    override func viewDidLoad() {
        super.viewDidLoad()
        filteredCurrencies = currencies
        searchBar.delegate = self
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CurrencyCell")
    }
    
    /// Called when the search bar text changes, filters currencies accordingly
    /// - Parameters:
    ///   - searchBar: The UISearchBar instance
    ///   - searchText: The current search text string
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            filteredCurrencies = currencies
        } else {
            filteredCurrencies = currencies.filter {
                $0.currencyCode.lowercased().contains(searchText.lowercased()) ||
                $0.countryName.lowercased().contains(searchText.lowercased())
            }
        }
        tableView.reloadData()
    }
    
    /// Returns the number of rows in the table view based on filtered currencies
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredCurrencies.count
    }
    
    /// Configures and returns a cell for the given index path with currency details and flag image
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CurrencyCell", for: indexPath)
        let currency = filteredCurrencies[indexPath.row]
        
        cell.textLabel?.text = "\(currency.currencyCode) - \(currency.countryName)"
        cell.imageView?.image = UIImage(named: currency.imageName)
        
        // Force the image to a fixed size for consistent UI appearance
        cell.imageView?.contentMode = .scaleAspectFit
        let itemSize = CGSize(width: 40, height: 40)
        UIGraphicsBeginImageContextWithOptions(itemSize, false, UIScreen.main.scale)
        cell.imageView?.image?.draw(in: CGRect(origin: .zero, size: itemSize))
        cell.imageView?.image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return cell
    }

    /// Called when a currency row is selected, triggers the selection callback and dismisses the view controller
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let c = filteredCurrencies[indexPath.row]
        didSelectCurrency?(c)
        dismiss(animated: true)
    }
    
    /// Returns the height for each row in the table view
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70 // Increased row height for better readability
    }
    
    /// Returns the height for the footer in each section, providing spacing below the list
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 10 // Spacing below the section
    }
}
