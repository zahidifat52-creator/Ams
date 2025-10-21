//
//  TherapyViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 13/10/25.
//

import UIKit

class TherapyViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var backButton: UIButton!
    // MARK: - Properties
    private var therapySessions: [TherapySession] = []
    
    // MARK: - Lifecycle Methods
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
        print("⬅️ Back button tapped in TherapyViewController!")
        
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
        let nib = UINib(nibName: "TherapySessionTableViewCell", bundle: nil)
        tableView.register(nib, forCellReuseIdentifier: "TherapySessionTableViewCell")
        
        // Set delegates
        tableView.delegate = self
        tableView.dataSource = self
        
        // Configure tableView appearance
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.showsVerticalScrollIndicator = false
        
        // Set row height with proper spacing
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 145
        
        // Add spacing between cells
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)
    }
    
    private func loadData() {
        // Sample data - Replace this with your actual data source
        //        therapySessions = [
        //            TherapySession(
        //                title: "Massage",
        //                duration: "50 Mins",
        //                remarks: "Lorem Ipsum is simply dummy text of the printing and typesetting industry",
        //                iconName: "Group 40433"
        //            ),
        //            TherapySession(
        //                title: "Physiotherapy",
        //                duration: "45 Mins",
        //                remarks: "Lorem Ipsum is simply dummy text of the printing and typesetting industry",
        //                iconName: "Group 40433"
        //            ),
        //            TherapySession(
        //                title: "Acupuncture",
        //                duration: "30 Mins",
        //                remarks: "Lorem Ipsum is simply dummy text of the printing and typesetting industry",
        //                iconName: "Group 40433"
        //            )
        //        ]
        
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource
extension TherapyViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TherapySessionTableViewCell", for: indexPath) as! TherapySessionTableViewCell
        
        // Configure cell with sample data
        cell.sessionTitleLabel.text = "Massage"
        cell.durationLabel.text = "50 Mins"
        cell.remarksDescriptionLabel.text = "Lorem Ipsum is simply dummy text of the printing and typesetting industry"
        cell.sessionIconImageView.image = UIImage(named: "Group 40433")
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension TherapyViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        print("Selected session at row: \(indexPath.row)")
        
        // Navigate to RehabViewController
        navigateToRehabViewController()
    }
    
    private func navigateToRehabViewController() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let rehabVC = storyboard.instantiateViewController(withIdentifier: "RehabViewController") as? RehabViewController {
            
            // Check if we have a navigation controller
            if let navigationController = self.navigationController {
                // Push with navigation controller
                navigationController.pushViewController(rehabVC, animated: true)
                print("✅ Navigating to RehabViewController from TherapyViewController")
            } else {
                // Present modally if no navigation controller
                rehabVC.modalPresentationStyle = .fullScreen
                present(rehabVC, animated: true, completion: nil)
                print("✅ Presenting RehabViewController modally")
            }
        } else {
            print("❌ Failed to instantiate RehabViewController")
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 145 // Fixed height for consistent spacing
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 145
    }
}
