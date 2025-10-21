//
//  TherapySessionTableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 13/10/25.
//

import UIKit

class TherapySessionTableViewCell: UITableViewCell {
    
    @IBOutlet weak var sessionIconImageView: UIImageView!
    @IBOutlet weak var sessionTitleLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var remarksLabel: UILabel!
    @IBOutlet weak var remarksDescriptionLabel: UILabel!
    @IBOutlet weak var containerView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        selectionStyle = .none
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    func configure(with session: TherapySession) {
        sessionTitleLabel.text = session.title
        durationLabel.text = session.duration
        remarksDescriptionLabel.text = session.remarks
        if let imageName = session.iconName {
            sessionIconImageView.image = UIImage(named: imageName)
        }
    }
}

// MARK: - Therapy Session Model
struct TherapySession {
    let title: String
    let duration: String
    let remarks: String
    let iconName: String?
}

