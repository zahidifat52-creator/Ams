//
//  HematologyViewController.swift
//  AMSApp
//
//  Created by Assistant on 03/10/25.
//

import UIKit

class HematologyViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Properties
    private var hematologyReports: [BioReport] = []
    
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
        let hemoglobinItems = [
            BioItem(title: "Hemoglobin (g/dL)", value: "14.2", normalRange: "12-16"),
            BioItem(title: "Hematocrit (%)", value: "42.5", normalRange: "36-46"),
            BioItem(title: "RBC Count (million/μL)", value: "4.8", normalRange: "4.0-5.5")
        ]
        
        let wbcItems = [
            BioItem(title: "WBC Count (cells/μL)", value: "7200", normalRange: "4000-11000"),
            BioItem(title: "Neutrophils (%)", value: "65", normalRange: "40-70"),
            BioItem(title: "Lymphocytes (%)", value: "28", normalRange: "20-40")
        ]
        
        let plateletItems = [
            BioItem(title: "Platelet Count (×10³/μL)", value: "285", normalRange: "150-450"),
            BioItem(title: "MPV (fL)", value: "9.2", normalRange: "7.5-11.5"),
            BioItem(title: "PDW (%)", value: "15.8", normalRange: "10-20")
        ]

        hematologyReports = [
            BioReport(title: "Hemoglobin", icon: "circlebadge.fill", items: hemoglobinItems, isExpanded: false),
            BioReport(title: "RBC Count", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "WBC Count", icon: "circlebadge.fill", items: wbcItems, isExpanded: false),
            BioReport(title: "Platelets", icon: "circlebadge.fill", items: plateletItems, isExpanded: false),
            BioReport(title: "Hematocrit", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "MCV", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "MCH", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "MCHC", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "RDW", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "ESR", icon: "circlebadge.fill", items: [], isExpanded: false)
        ]
    }
}

extension HematologyViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return hematologyReports.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BioTableViewCell", for: indexPath) as! BioTableViewCell
        let hematologyReport = hematologyReports[indexPath.row]
        cell.configure(with: hematologyReport)
        cell.delegate = self
        return cell
    }
}

extension HematologyViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let hematologyReport = hematologyReports[indexPath.row]
        print("Selected: \(hematologyReport.title)")
    }
}

// MARK: - BioTableViewCellDelegate
extension HematologyViewController: BioTableViewCellDelegate {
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
extension HematologyViewController: ContentReportViewControllerDelegate {
    func contentReportViewControllerDidDismiss(_ viewController: ContentReportViewController) {
        // Handle any cleanup or updates when the content report is dismissed
        print("ContentReportViewController dismissed")
    }
}
