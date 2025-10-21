//
//  CompetitionCollectionViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 01/10/25.
//

import UIKit

class CompetitionCollectionViewCell: UICollectionViewCell {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backgroundImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    private func setupUI() {
        // Add corner radius to match reference design with more prominent rounded corners
        self.layer.cornerRadius = 24
        self.clipsToBounds = true
        
        backgroundImageView?.layer.cornerRadius = 24
        backgroundImageView?.clipsToBounds = true
        backgroundImageView.contentMode = .scaleAspectFill
    }
    
    // MARK: - Configuration
    func configure(imageName: String) {
        backgroundImageView?.image = UIImage(named: imageName)
    }

}
