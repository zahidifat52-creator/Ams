//
//  UpdatedReportViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 15/10/25.
//

import UIKit

class UpdatedReportViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableViewOutlet: UITableView!
    @IBOutlet weak var backButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackButton()
    }
    
    // MARK: - Back Button Setup
    private func setupBackButton() {
        // Enable user interaction
        backButton.isUserInteractionEnabled = true
        
        // Add action to back button
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
    }
    
    @objc private func backButtonTapped() {
        print("⬅️ Back button tapped in UpdatedReportViewController!")
        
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
    
    // MARK: - Actions
    
    
    
    @IBAction func biochemicalReportButtonTapped(_ sender: UIButton) {
        navigateToBioReport()
    }
    
    
    
    @IBAction func hematologyReportButtonTapped(_ sender: UIButton) {
        
        navigateToHematologyReport()
        
    }
    

    private func navigateToBioReport() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let bioReportVC = storyboard.instantiateViewController(withIdentifier: "BioReportViewController") as? BioReportViewController {
            navigationController?.pushViewController(bioReportVC, animated: true)
        } else {
            print("❌ Failed to instantiate BioReportViewController")
        }
    }
    
    
    
    private func navigateToHematologyReport() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let hematologyReportVC = storyboard.instantiateViewController(withIdentifier: "HematologyViewController") as? HematologyViewController {
            navigationController?.pushViewController(hematologyReportVC, animated: true)
        } else {
            print("❌ Failed to instantiate BioReportViewController")
        }
    }
}
