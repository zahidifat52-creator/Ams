//
//  MySessionTableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 13/10/25.
//

import UIKit

protocol MySessionTableViewCellDelegate: AnyObject {
    func mySessionCellDidTapEnterButton(_ cell: MySessionTableViewCell)
}

class MySessionTableViewCell: UITableViewCell {
    
    // MARK: - IBOutlets
    @IBOutlet weak var enterButton: UIButton!
    
    // MARK: - Properties
    weak var delegate: MySessionTableViewCellDelegate?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    // MARK: - Actions
    @IBAction func enterButtonTapped(_ sender: UIButton) {
        delegate?.mySessionCellDidTapEnterButton(self)
    }
}
