//
//  TournamentCollectionViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 07/10/25.
//

import UIKit

class TournamentCollectionViewCell: UICollectionViewCell {
    
    // MARK: - IBOutlets
    @IBOutlet weak var competitionLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var dateStackView: UIStackView!
    @IBOutlet weak var monthYearLabel: UILabel! // "October 2025" label
    @IBOutlet weak var daysLabel: UILabel!
    @IBOutlet weak var daysToGoLabel: UILabel!
    @IBOutlet weak var trophyImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    private func setupUI() {
        // Set up corner radius and shadow
        layer.cornerRadius = 12
        layer.masksToBounds = false
        
        // Set up trophy image
        trophyImageView?.tintColor = .systemYellow
    }

    // MARK: - Configuration
    func configure(title: String, date: String, daysLeft: Int, backgroundColor: UIColor = .systemTeal) {
        titleLabel?.text = title
        daysLabel?.text = "\(daysLeft)"
        daysToGoLabel?.text = "Days to go"
        
        // Set background color
        self.backgroundColor = backgroundColor
        
        // Hide the month/year label since we're showing exact API dates
        monthYearLabel?.isHidden = true
        
        // Configure date display
        if let dateStackView = dateStackView {
            dateStackView.isHidden = date.isEmpty
            
            // Find the first label in the stack view (the date range label)
            // and update it with the API date
            if let firstLabel = dateStackView.arrangedSubviews.first as? UILabel {
                firstLabel.text = date
            }
        }
        
        print("📱 TournamentCollectionViewCell: Configured with title='\(title)', date='\(date)', daysLeft=\(daysLeft)")
        print("📱 TournamentCollectionViewCell: daysLabel.text = '\(daysLabel?.text ?? "nil")'")
        print("📱 TournamentCollectionViewCell: daysToGoLabel.text = '\(daysToGoLabel?.text ?? "nil")'")
        print("📱 TournamentCollectionViewCell: Hidden month/year label, showing exact API dates")
    }
}
