//
//  ChartViewController.swift
//  CurrencyConverter
//
//  Created by Jennifer Chukwuemeka on 09/08/2025.
//

import UIKit
import Charts
import DGCharts
import CoreGraphics




/// ViewController to display a line chart of currency exchange rates over time.
/// Uses Charts library with a customized X-axis date formatter and balloon marker tooltip.
class ChartViewController: UIViewController {
    
    /// The line chart view outlet connected from storyboard.
    @IBOutlet weak var lineChartView: LineChartView!
    
    /// The data entries for the line chart.
    /// When set, updates the chart if view is loaded.
    var chartData: [ChartDataEntry] = [] {
        didSet {
            if isViewLoaded {
                setChartData()
            }
        }
    }
    
    /// The labels representing dates for the X-axis.
    /// When set, updates the X-axis formatter and marker with new dates.
    var dateLabels: [String] = [] {
        didSet {
            if isViewLoaded {
                lineChartView.xAxis.valueFormatter = DateAxisValueFormatter(dates: dateLabels)
                if let marker = lineChartView.marker as? BalloonMarker {
                    marker.updateDates(dateLabels)
                }
                lineChartView.setNeedsDisplay()
            }
        }
    }

    /// Called after the controller's view is loaded into memory.
    /// Configures chart setup and initial data display.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupChart()
        setChartData()
    }
    
    /// Sets up the chart view appearance, axes, animations, and marker tooltip.
    func setupChart() {
        // Background and styling
        lineChartView.backgroundColor = NSUIColor(red: 17/255, green: 105/255, blue: 255/255, alpha: 1)
        lineChartView.layer.cornerRadius = 16
        lineChartView.clipsToBounds = true
        
        // Interaction settings
        lineChartView.setScaleEnabled(false)
        lineChartView.pinchZoomEnabled = false
        lineChartView.rightAxis.enabled = false
        
        // Left axis styling
        let left = lineChartView.leftAxis
        left.labelFont = .systemFont(ofSize: 12, weight: .medium)
        left.setLabelCount(6, force: false)
        left.labelTextColor = .white
        left.axisLineColor = .clear
        left.gridColor = .white.withAlphaComponent(0.08)
        left.gridLineDashLengths = [4, 6]
        
        // X-axis styling
        let xAxis = lineChartView.xAxis
        xAxis.labelPosition = .bottom
        xAxis.yOffset = -5
        xAxis.labelFont = .systemFont(ofSize: 12, weight: .medium)
        xAxis.setLabelCount(7, force: false)
        xAxis.granularity = 1
        xAxis.granularityEnabled = true
        xAxis.labelRotationAngle = -45
        xAxis.labelTextColor = .white
        xAxis.axisLineColor = .clear
        xAxis.gridColor = .clear
        xAxis.valueFormatter = DateAxisValueFormatter(dates: dateLabels)
        
        // Legend and animation
        lineChartView.legend.enabled = false
        lineChartView.animate(xAxisDuration: 1.2, easingOption: .easeInOutQuart)
        
        // Balloon marker setup for tooltips
        let marker = BalloonMarker(
            color: .systemGreen,
            font: .systemFont(ofSize: 12, weight: .semibold),
            textColor: .white,
            insets: UIEdgeInsets(top: 6, left: 8, bottom: 6, right: 8),
            dates: dateLabels
        )
        marker.chartView = lineChartView
        marker.minimumSize = CGSize(width: 75, height: 36)
        lineChartView.marker = marker
    }
    
    /// Sets or refreshes the data displayed on the chart.
    /// Configures visual style of the line dataset.
    func setChartData() {
        guard !chartData.isEmpty else { return }

        let set = LineChartDataSet(entries: chartData, label: "Exchange Rate")
        set.mode = .cubicBezier
        set.drawCirclesEnabled = false
        set.lineWidth = 3
        set.setColor(.white)
        set.fillAlpha = 1
        set.drawFilledEnabled = true
        set.fillColor = UIColor.white.withAlphaComponent(0.2)
        set.highlightColor = .systemGreen
        set.drawHorizontalHighlightIndicatorEnabled = false

        let data = LineChartData(dataSet: set)
        data.setDrawValues(false)

        lineChartView.data = data
    }
    
    // MARK: - Axis Value Formatter
    
    /// Custom formatter to convert X-axis double values into date strings.
    class DateAxisValueFormatter: NSObject, AxisValueFormatter {
        private let dates: [String]
        
        /// Initializes the formatter with an array of date strings.
        /// - Parameter dates: Array of dates in string format corresponding to X-axis labels.
        init(dates: [String]) {
            self.dates = dates
        }
        
        /// Converts the X-axis value to the corresponding date string label.
        /// - Parameters:
        ///   - value: The numeric value on the axis.
        ///   - axis: The axis for which the value is formatted.
        /// - Returns: The date string corresponding to the axis value.
        func stringForValue(_ value: Double, axis: AxisBase?) -> String {
            let index = Int(value)
            guard index >= 0, index < dates.count else { return "" }
            return dates[index]
        }
    }
    
    // MARK: - BalloonMarker (tooltip)
    
    /// Custom marker to display a tooltip with date and value near chart points.
    open class BalloonMarker: MarkerImage {
        open var color: NSUIColor
        var dates: [String] = []
        open var arrowSize = CGSize(width: 12, height: 8)
        open var font: UIFont
        open var textColor: NSUIColor
        open var insets: UIEdgeInsets
        open var minimumSize = CGSize()
        
        fileprivate var label: String = ""
        fileprivate var _labelSize: CGSize = .zero
        fileprivate var _paragraphStyle: NSMutableParagraphStyle?
        fileprivate var _drawAttributes = [NSAttributedString.Key: Any]()
        
        /// Creates a new balloon marker.
        /// - Parameters:
        ///   - color: Background color of the tooltip.
        ///   - font: Font used for the tooltip text.
        ///   - textColor: Text color.
        ///   - insets: Insets around the text inside the balloon.
        ///   - dates: Array of date strings for display in the tooltip.
        public init(color: NSUIColor, font: UIFont, textColor: NSUIColor, insets: UIEdgeInsets, dates: [String] = []) {
            self.color = color
            self.font = font
            self.dates = dates
            self.textColor = textColor
            self.insets = insets
            _paragraphStyle = NSParagraphStyle.default.mutableCopy() as? NSMutableParagraphStyle
            _paragraphStyle?.alignment = .center
            super.init()
        }
        
        /// Updates the dates displayed by the marker tooltip.
        /// - Parameter dates: New array of date strings.
        func updateDates(_ dates: [String]) {
            self.dates = dates
        }
        
        /// Calculates the drawing offset to position the tooltip properly.
        /// - Parameter point: The point on the chart where marker is drawn.
        /// - Returns: The offset point for drawing.
        open override func offsetForDrawing(atPoint point: CGPoint) -> CGPoint {
            var offset = self.offset
            let size = self.size
            let chart = self.chartView
            
            if let chart = chart {
                // center horizontally by default
                offset.x = -size.width / 2.0
                // place above the point
                offset.y = -size.height - arrowSize.height - 4
                // adjust offset if tooltip goes off screen
                if point.x + offset.x < 0.0 {
                    offset.x = -point.x + 4.0
                } else if point.x + size.width + offset.x > chart.bounds.size.width {
                    offset.x = chart.bounds.size.width - point.x - size.width - 4.0
                }
            }
            return offset
        }
        
        /// Draws the balloon marker with rounded rectangle and arrow pointing to the data point.
        /// - Parameters:
        ///   - context: The graphics context to draw in.
        ///   - point: The chart point where marker is drawn.
        open override func draw(context: CGContext, point: CGPoint) {
            guard label.count > 0 else { return }
            let offset = offsetForDrawing(atPoint: point)
            let size = self.size
            
            var rect = CGRect(origin: CGPoint(x: point.x + offset.x, y: point.y + offset.y), size: size)
            
            context.saveGState()
            context.setFillColor(color.cgColor)
            
            // Draw rounded rect
            let radius: CGFloat = 6.0
            let path = CGMutablePath()
            path.addRoundedRect(in: rect, cornerWidth: radius, cornerHeight: radius)
            
            // Draw arrow triangle pointing to data point
            let arrowPoint = CGPoint(x: point.x, y: point.y)
            let arrowLeft = CGPoint(x: arrowPoint.x - arrowSize.width / 2.0, y: rect.maxY)
            let arrowRight = CGPoint(x: arrowPoint.x + arrowSize.width / 2.0, y: rect.maxY)
            path.move(to: arrowLeft)
            path.addLine(to: arrowPoint)
            path.addLine(to: arrowRight)
            
            context.addPath(path)
            context.fillPath()
            
            // Draw the text inside the balloon
            rect.origin.y += insets.top
            rect.size.height -= insets.top + insets.bottom
            
            UIGraphicsPushContext(context)
            label.draw(in: rect, withAttributes: _drawAttributes)
            UIGraphicsPopContext()
            
            context.restoreGState()
        }
        
        /// Refreshes the content of the marker when the highlighted chart entry changes.
        /// - Parameters:
        ///   - entry: The chart data entry currently highlighted.
        ///   - highlight: The highlight object containing details about the highlight.
        open override func refreshContent(entry: ChartDataEntry, highlight: Highlight) {
            let dateIndex = Int(entry.x)
            let dateString = (dateIndex >= 0 && dateIndex < dates.count) ? dates[dateIndex] : ""

            // Format label with date and value
            label = "\(dateString)\n\(String(format: "%.3f", entry.y))"

            _drawAttributes.removeAll()
            _drawAttributes[.font] = self.font
            _drawAttributes[.paragraphStyle] = _paragraphStyle
            _drawAttributes[.foregroundColor] = self.textColor

            _labelSize = label.size(withAttributes: _drawAttributes)

            var size = CGSize()
            size.width = _labelSize.width + insets.left + insets.right
            size.height = _labelSize.height + insets.top + insets.bottom
            if size.width < minimumSize.width {
                size.width = minimumSize.width
            }
            if size.height < minimumSize.height {
                size.height = minimumSize.height
            }
            self.size = size
        }
    }
}
