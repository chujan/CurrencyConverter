//
//  RateMarkerView.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 09/08/2025.
//

import Foundation
import Charts
import UIKit
import DGCharts
class RateMarkerView: MarkerView {
    private var color: UIColor
    private var font: UIFont
    private var textColor: UIColor
    private var insets: UIEdgeInsets
    private var text: String = ""
    private var labelSize: CGSize = .zero
    
    private var dates: [String] = []   // <-- add this
    
    init(color: UIColor, font: UIFont, textColor: UIColor, insets: UIEdgeInsets, dates: [String] = []) {
        self.color = color
        self.font = font
        self.textColor = textColor
        self.insets = insets
        self.dates = dates                  // <-- init dates
        super.init(frame: .zero)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updateDates(_ dates: [String]) {
        self.dates = dates
    }
    
    override func refreshContent(entry: ChartDataEntry, highlight: Highlight) {
        let dateIndex = Int(entry.x)
        let dateString = (dateIndex >= 0 && dateIndex < dates.count) ? dates[dateIndex] : ""
        text = "\(dateString)\n\(String(format: "%.3f", entry.y))"
        
        labelSize = text.size(withAttributes: [NSAttributedString.Key.font: font])
        layoutIfNeeded()
    }
    
    override func draw(context: CGContext, point: CGPoint) {
        let rect = CGRect(
            origin: CGPoint(x: point.x - labelSize.width/2 - insets.left,
                            y: point.y - labelSize.height - insets.top - 10),
            size: CGSize(width: labelSize.width + insets.left + insets.right,
                         height: labelSize.height + insets.top + insets.bottom)
        )
        
        // Draw rounded rect
        context.setFillColor(color.cgColor)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 6)
        context.addPath(path.cgPath)
        context.fillPath()
        
        // Draw text
        UIGraphicsPushContext(context)
        text.draw(in: rect.inset(by: insets),
                  withAttributes: [.font: font, .foregroundColor: textColor])
        UIGraphicsPopContext()
    }
    
    override func offsetForDrawing(atPoint point: CGPoint) -> CGPoint {
        return CGPoint.zero
    }
}


// MARK: - Helper: Create UIImage from CALayer
extension UIImage {
    static func image(fromLayer layer: CALayer) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(layer.frame.size, false, 0)
        layer.render(in: UIGraphicsGetCurrentContext()!)
        let outputImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return outputImage
    }
}
