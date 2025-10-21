//
//  ReportsTableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 03/10/25.
//

import UIKit

class ReportsTableViewCell: UITableViewCell {
    
    // MARK: - IBOutlets (These need to be connected in XIB)
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var verifiedByLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var athleteLabel: UILabel!
    @IBOutlet weak var nsrsIDLabel: UILabel!
    @IBOutlet weak var samplesLabel: UILabel!
    @IBOutlet weak var downloadButton: UIButton!
    @IBOutlet weak var viewReportButton: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    private func setupUI() {
        // Set up cell appearance
        self.backgroundColor = .clear
        self.selectionStyle = .none
        
        // Set up button actions
        downloadButton?.addTarget(self, action: #selector(downloadButtonTapped), for: .touchUpInside)
        viewReportButton?.addTarget(self, action: #selector(viewReportButtonTapped), for: .touchUpInside)
    }
  
    @objc private func downloadButtonTapped() {
        print("Download button tapped")
        // Handle download action
    }
    
    @objc private func viewReportButtonTapped() {
        print("View report button tapped")
        // Handle view report action
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
}
