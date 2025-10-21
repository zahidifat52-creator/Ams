//
//  ProfileViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 01/10/25.
//

import UIKit

class ProfileViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backButton: UIButton!
//    @IBOutlet weak var profileImageView: UIImageView!
//    @IBOutlet weak var cameraButton: UIButton!
//    @IBOutlet weak var nameLabel: UILabel!
//    
//    // Icon-based information blocks
//    @IBOutlet weak var ageIconView: UIView!
//    @IBOutlet weak var ageValueLabel: UILabel!
//    @IBOutlet weak var ageLabel: UILabel!
//    
//    @IBOutlet weak var nsrsIconView: UIView!
//    @IBOutlet weak var nsrsValueLabel: UILabel!
//    @IBOutlet weak var nsrsLabel: UILabel!
//    
//    @IBOutlet weak var sportIconView: UIView!
//    @IBOutlet weak var sportValueLabel: UILabel!
//    @IBOutlet weak var sportLabel: UILabel!
//    
//    // Detailed information card
//    @IBOutlet weak var detailsCardView: UIView!
//    @IBOutlet weak var centerValueLabel: UILabel!
//    @IBOutlet weak var heightValueLabel: UILabel!
//    @IBOutlet weak var weightValueLabel: UILabel!
//    @IBOutlet weak var genderValueLabel: UILabel!
//    
//    // Footer buttons
//    @IBOutlet weak var privacyPolicyButton: UIButton!
//    @IBOutlet weak var logOutButton: UIButton!
//    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackButton()
//        setupUI()
    }
    
    // MARK: - Back Button Setup
    private func setupBackButton() {
        // Enable user interaction
        backButton.isUserInteractionEnabled = true
        
        // Add action to back button
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
    }
    
    @objc private func backButtonTapped() {
        print("⬅️ Back button tapped in ProfileViewController!")
        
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
    
//    // MARK: - Setup
//    private func setupUI() {
//        // Setup profile image
//        profileImageView.layer.cornerRadius = profileImageView.frame.width / 2
//        profileImageView.clipsToBounds = true
//        
//        // Setup icon views
//        setupIconView(ageIconView, backgroundColor: UIColor.systemPurple.withAlphaComponent(0.3))
//        setupIconView(nsrsIconView, backgroundColor: UIColor.systemPink.withAlphaComponent(0.3))
//        setupIconView(sportIconView, backgroundColor: UIColor.systemGreen.withAlphaComponent(0.3))
//        
//        // Setup details card
//        detailsCardView.layer.cornerRadius = 12
//        detailsCardView.backgroundColor = UIColor.systemGray6
//    }
//    
//    private func setupIconView(_ view: UIView, backgroundColor: UIColor) {
//        view.layer.cornerRadius = view.frame.width / 2
//        view.backgroundColor = backgroundColor
//    }
//    
//    // MARK: - IBActions
//    @IBAction func cameraButtonTapped(_ sender: UIButton) {
//        // Handle profile picture change
//        print("Camera button tapped")
//    }
//    
//    @IBAction func privacyPolicyButtonTapped(_ sender: UIButton) {
//        // Handle privacy policy
//        print("Privacy Policy tapped")
//    }
//    
//    @IBAction func logOutButtonTapped(_ sender: UIButton) {
//        // Handle logout
//        print("Log Out tapped")
//    }
}
