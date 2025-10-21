//
//  DietableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 06/10/25.
//

import UIKit

class DietableViewCell: UITableViewCell {
    
    // MARK: - IBOutlets
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var mealTypeLabel: UILabel!
    @IBOutlet weak var calorieLabel: UILabel!
    @IBOutlet weak var foodNameLabel: UILabel!
    @IBOutlet weak var portionLabel: UILabel!
    @IBOutlet weak var foodImageView: UIImageView!
    @IBOutlet weak var logButton: UIButton!
    @IBOutlet weak var vegetarianIcon: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    private func setupUI() {
        // Container styling - exact match to your design
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 6
        
        // Add padding to container view for better spacing
        containerView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        
        // Food image styling
        foodImageView.layer.cornerRadius = 8
        foodImageView.contentMode = .scaleAspectFill
        foodImageView.clipsToBounds = true
        foodImageView.backgroundColor = .systemGray6
        
        // Log button styling - exact match
        logButton.layer.cornerRadius = 16
        logButton.layer.borderWidth = 1
        logButton.layer.borderColor = UIColor.systemGray4.cgColor
        logButton.setTitleColor(.black, for: .normal)
        logButton.titleLabel?.font = UIFont.systemFont(ofSize: 9, weight: .semibold)
        logButton.backgroundColor = .clear
        
        // Labels styling - exact font sizes and weights
        mealTypeLabel.font = UIFont.systemFont(ofSize: 9, weight: .semibold)
        mealTypeLabel.textColor = .black
        mealTypeLabel.numberOfLines = 1
        mealTypeLabel.lineBreakMode = .byTruncatingTail
        
        calorieLabel.font = UIFont.systemFont(ofSize: 9, weight: .semibold)
        calorieLabel.textColor = .black
        calorieLabel.numberOfLines = 1
        calorieLabel.lineBreakMode = .byTruncatingTail
        
        foodNameLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        foodNameLabel.textColor = .black
        foodNameLabel.numberOfLines = 2 // Allow 2 lines for longer food names
        foodNameLabel.lineBreakMode = .byTruncatingTail
        
        portionLabel.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        portionLabel.textColor = .systemGray
        portionLabel.numberOfLines = 2 // Allow 2 lines for portion details
        portionLabel.lineBreakMode = .byTruncatingTail
        
        // Vegetarian icon styling
        vegetarianIcon.contentMode = .scaleAspectFit
        vegetarianIcon.tintColor = .systemGreen
        
        selectionStyle = .none
        backgroundColor = .clear
    }
    
    func configure(with item: DietItem) {
        mealTypeLabel.text = item.mealType
        calorieLabel.text = item.calories
        foodNameLabel.text = item.foodName
        portionLabel.text = item.portion
//        foodImageView.image = UIImage(named: item.imageName)
        vegetarianIcon.isHidden = !item.isVegetarian
        
//        if item.isVegetarian {
//            vegetarianIcon.image = UIImage(systemName: "veg")
//            vegetarianIcon.tintColor = .systemGreen
//        }
    }
}

struct DietItem {
    let mealType: String
    let calories: String
    let foodName: String
    let portion: String
    let imageName: String
    let isVegetarian: Bool
}
