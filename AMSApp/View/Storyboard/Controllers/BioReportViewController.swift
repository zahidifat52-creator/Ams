//
//  BioReportViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 03/10/25.
//

import UIKit

class BioReportViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var backButton: UIButton!
    // MARK: - Properties
    private var bioReports: [BioReport] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackButton()
        setupTableView()
        setupSampleData()
    }
    
    // MARK: - Back Button Setup
    private func setupBackButton() {
        // Enable user interaction
        backButton.isUserInteractionEnabled = true
        
        // Add action to back button
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
    }
    
    @objc private func backButtonTapped() {
        print("⬅️ Back button tapped in BioReportViewController!")
        
        // Check if we're in a navigation controller
        if let navigationController = self.navigationController {
            // Simply pop to the previous view controller
            navigationController.popViewController(animated: true)
            print("✅ Navigated back to previous view controller")
        } else {
            // If presented modally, dismiss
            dismiss(animated: true, completion: nil)
            print("✅ Dismissed view controller")
        }
    }
    
    // MARK: - Setup Methods
    private func setupTableView() {
        // Register the custom cell
        let nib = UINib(nibName: "BioTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "BioTableViewCell")
        
        // Set delegates
        tableView.delegate = self
        tableView.dataSource = self
        
        // Configure table view
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 85
    }
    
    private func setupSampleData() {
        let ironItems = [
            BioItem(title: "Hemoglobin (gm%)", value: "12", normalRange: "14-18"),
            BioItem(title: "Serum Iron (ug/dl)", value: "25", normalRange: "60-170"),
            BioItem(title: "Ferritin (ng/mL)", value: "122", normalRange: "15-200"),
            BioItem(title: "UIBC (ug/dl)", value: "435", normalRange: "150-400"),
            BioItem(title: "TIBC (ug/dl)", value: "65", normalRange: "250-450"),
            BioItem(title: "Transferring Saturation", value: "35", normalRange: "20-50")
        ]

        // Create sample items for other categories
        let metabolitesItems = [
            BioItem(title: "Glucose (mg/dl)", value: "95", normalRange: "70-100"),
            BioItem(title: "Creatinine (mg/dl)", value: "1.2", normalRange: "0.6-1.2"),
            BioItem(title: "Urea (mg/dl)", value: "25", normalRange: "15-45")
        ]
        
        let lipidItems = [
            BioItem(title: "Total Cholesterol (mg/dl)", value: "180", normalRange: "<200"),
            BioItem(title: "HDL (mg/dl)", value: "45", normalRange: ">40"),
            BioItem(title: "LDL (mg/dl)", value: "120", normalRange: "<100")
        ]
        
        let liverItems = [
            BioItem(title: "ALT (U/L)", value: "35", normalRange: "7-56"),
            BioItem(title: "AST (U/L)", value: "28", normalRange: "10-40"),
            BioItem(title: "Bilirubin (mg/dl)", value: "0.8", normalRange: "0.3-1.2")
        ]

        bioReports = [
            BioReport(title: "Iron Profile", icon: "circlebadge.fill", items: ironItems, isExpanded: false),
            BioReport(title: "Metabolites", icon: "circlebadge.fill", items: metabolitesItems, isExpanded: false),
            BioReport(title: "Lipid Profile", icon: "circlebadge.fill", items: lipidItems, isExpanded: false),
            BioReport(title: "Liver Function", icon: "circlebadge.fill", items: liverItems, isExpanded: false),
            BioReport(title: "Kidney Function", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Thyroid Function", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Electrolytes", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Blood Sugar", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "B12 Level", icon: "circlebadge.fill", items: [], isExpanded: false),
            BioReport(title: "Vitamin D", icon: "circlebadge.fill", items: [], isExpanded: false)
        ]
    }
}

// MARK: - UITableViewDataSource
extension BioReportViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return bioReports.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BioTableViewCell", for: indexPath) as! BioTableViewCell
        let bioReport = bioReports[indexPath.row]
        cell.configure(with: bioReport)
        cell.delegate = self
        return cell
    }
}

// MARK: - UITableViewDelegate
extension BioReportViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let bioReport = bioReports[indexPath.row]
        print("Selected: \(bioReport.title)")
        // Handle cell selection here
    }
}

// MARK: - BioReport Model
struct BioReport {
    let title: String
    let icon: String
    var items: [BioItem]
    var isExpanded: Bool
}

struct BioItem {
    let title: String
    let value: String
    let normalRange: String
}

extension BioReportViewController: BioTableViewCellDelegate {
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
extension BioReportViewController: ContentReportViewControllerDelegate {
    func contentReportViewControllerDidDismiss(_ viewController: ContentReportViewController) {
        // Handle any cleanup or updates when the content report is dismissed
        print("ContentReportViewController dismissed")
    }
}
