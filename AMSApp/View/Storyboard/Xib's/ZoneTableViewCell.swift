//
//  ZoneTableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 01/10/25.
//

import UIKit

class ZoneTableViewCell: UITableViewCell {
    
    @IBOutlet weak var dayLabel: UILabel!
    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var eventLabel: UILabel!
    @IBOutlet weak var levelLabel: UILabel!
    @IBOutlet weak var badgeImageView: UIImageView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var dateContainerView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        selectionStyle = .none
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    func configure(day: String, month: String, title: String, event: String, level: String, badgeImage: String) {
        dayLabel.text = day
        monthLabel.text = month
        titleLabel.text = title
        eventLabel.text = event
        levelLabel.text = level
        badgeImageView.image = UIImage(named: badgeImage)
    }
    
}
