//
//  CarePlanViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 13/10/25.
//

import UIKit

class CarePlanViewController: UIViewController {
    
//MARK: IBOutlets
    @IBOutlet weak var tableViewOutlet: UITableView!
    @IBOutlet weak var backButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupBackButton()
        setupTableView()
        loadData()
    }
    
    // MARK: - Setup Methods
    private func setupBackButton() {
        // Enable user interaction
        backButton.isUserInteractionEnabled = true
        
        // Add action to back button
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
    }
    
    @objc private func backButtonTapped() {
        print("⬅️ Back button tapped in CarePlanViewController!")
        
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
    
    private func setupTableView() {
        // Register the XIB for the custom cell
        let nib = UINib(nibName: "CarePlanTableViewCell", bundle: nil)
        tableViewOutlet.register(nib, forCellReuseIdentifier: "CarePlanTableViewCell")
        
        // Set delegates
        tableViewOutlet.delegate = self
        tableViewOutlet.dataSource = self
        
        // Configure tableView appearance
        tableViewOutlet.separatorStyle = .none
        tableViewOutlet.backgroundColor = .clear
        tableViewOutlet.showsVerticalScrollIndicator = false
        
        // Set row height with proper spacing
        tableViewOutlet.rowHeight = UITableView.automaticDimension
        tableViewOutlet.estimatedRowHeight = 145
        
        // Add spacing between cells
        tableViewOutlet.contentInset = UIEdgeInsets(top: 20, left: 0, bottom: 20, right: 0)
        
        // Add spacing between sections (acts as spacing between cells)
        tableViewOutlet.sectionHeaderHeight = 12
        tableViewOutlet.sectionFooterHeight = 0
    }
    private func loadData() {

        
        tableViewOutlet.reloadData()
    }


}



// MARK: - UITableViewDataSource
extension CarePlanViewController: UITableViewDataSource {

    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        headerView.backgroundColor = .clear
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 12
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CarePlanTableViewCell", for: indexPath) as! CarePlanTableViewCell
        
        // Configure cell with sample data
//        cell.exerciseTitleLabel.text = "Seated Assisted Leg Extensions"
//        cell.set1TitleLabel.text = "SET 01"
//        cell.set1ValueLabel.text = "40"
//        cell.set2TitleLabel.text = "SET 02"
//        cell.set2ValueLabel.text = "35"
//        cell.set3TitleLabel.text = "SET 03"
//        cell.set3ValueLabel.text = "30"
//        cell.set4TitleLabel.text = "SET 04"
//        cell.set4ValueLabel.text = "25"
        
        return cell
    }
}


// MARK: - UITableViewDelegate
extension CarePlanViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        print("Selected session at row: \(indexPath.row)")
        
        // Handle cell selection here
        // You can navigate to detail screen or show more information
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 145 // Fixed height for consistent spacing
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 145
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0
    }
}


    
    
   

