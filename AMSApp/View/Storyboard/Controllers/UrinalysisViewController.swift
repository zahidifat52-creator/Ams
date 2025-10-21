//
//  UrinalysisViewController.swift
//  AMSApp
//
//  Created by Assistant on 03/10/25.
//

import UIKit

class UrinalysisViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Properties
    private var urinalysisReports: [BioReport] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupSampleData()
    }
    
    private func setupTableView() {
        let nib = UINib(nibName: "BioTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "BioTableViewCell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 85
    }
    
    private func setupSampleData() {
        let colorItems = [
            BioItem(title: "Color", value: "Yellow", normalRange: "Pale to Dark Yellow"),
            BioItem(title: "Appearance", value: "Clear", normalRange: "Clear to Slightly Hazy"),
            BioItem(title: "Clarity", value: "Clear", normalRange: "Clear")
        ]
        
        let chemicalItems = [
            BioItem(title: "pH", value: "6.5", normalRange: "4.5-8.0"),
            BioItem(title: "Specific Gravity", value: "1.015", normalRange: "1.003-1.030"),
            BioItem(title: "Protein", value: "Negative", normalRange: "Negative")
        ]
        
        let glucoseItems = [
            BioItem(title: "Glucose", value: "Negative", normalRange: "Negative"),
            BioItem(title: "Ketones", value: "Negative", normalRange: "Negative"),
            BioItem(title: "Blood", value: "Negative", normalRange: "Negative")
        ]

        urinalysisReports = [
            BioReport(title: "Color", icon: "circlebadge.fill", items: colorItems, isExpanded: false),
            BioReport(title: "Appearance", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Specific Gravity", icon: "circlebadge.fill", items: chemicalItems, isExpanded: false),
            BioReport(title: "pH", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Protein", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Glucose", icon: "circlebadge.fill", items: glucoseItems, isExpanded: false),
            BioReport(title: "Ketones", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Blood", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Leukocyte Esterase", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Nitrite", icon: "circlebadge.fill", items: [], isExpanded: false)
        ]
    }
}

extension UrinalysisViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return urinalysisReports.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BioTableViewCell", for: indexPath) as! BioTableViewCell
        let urinalysisReport = urinalysisReports[indexPath.row]
        cell.configure(with: urinalysisReport)
        cell.delegate = self
        return cell
    }
}

extension UrinalysisViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let urinalysisReport = urinalysisReports[indexPath.row]
        print("Selected: \(urinalysisReport.title)")
    }
}

// MARK: - BioTableViewCellDelegate
extension UrinalysisViewController: BioTableViewCellDelegate {
    func bioCellDidToggle(_ cell: BioTableViewCell) {
        // This method is not used anymore, but keeping for compatibility
    }
    
    func bioCellDidTapPlus(_ cell: BioTableViewCell) {
        // Smooth animation for cell expansion/collapse
        UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut, .allowUserInteraction], animations: {
            self.tableView.beginUpdates()
            self.tableView.endUpdates()
        }, completion: nil)
    }
}

// MARK: - ContentReportViewControllerDelegate
extension UrinalysisViewController: ContentReportViewControllerDelegate {
    func contentReportViewControllerDidDismiss(_ viewController: ContentReportViewController) {
        // Handle any cleanup or updates when the content report is dismissed
        print("ContentReportViewController dismissed")
    }
}


