//
//  BioTableViewCell.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 03/10/25.
//

import UIKit

protocol BioTableViewCellDelegate: AnyObject {
    func bioCellDidToggle(_ cell: BioTableViewCell)
    func bioCellDidTapPlus(_ cell: BioTableViewCell)
}

class BioTableViewCell: UITableViewCell {
    
    // MARK: - IBOutlets
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var itemsStackView: UIStackView!

    // MARK: - Properties
    weak var delegate: BioTableViewCellDelegate?
    private var bioReport: BioReport?
    private var stackViewHeightConstraint: NSLayoutConstraint?

    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Find and store the height constraint
        stackViewHeightConstraint = itemsStackView.constraints.first { $0.firstAttribute == .height }
        
        addButton?.removeTarget(nil, action: nil, for: .allEvents)
        addButton?.addTarget(self, action: #selector(didTapAddButton(_:)), for: .touchUpInside)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
  
    
    // MARK: - Configuration
    func configure(with bioReport: BioReport) {
        self.bioReport = bioReport
        
        titleLabel.text = bioReport.title
        iconImageView.image = UIImage(systemName: bioReport.icon)
        
        // Set the appropriate icon based on expansion state
        updateButtonIcon()
        
        // Configure items stack view
        configureItemsStackView()
    }
    
    private func configureItemsStackView() {
        // Clear existing arranged subviews
        itemsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let isExpanded = bioReport?.isExpanded ?? false
        let hasItems = !(bioReport?.items.isEmpty ?? true)
        
        if isExpanded && hasItems {
            // Show items when expanded
            for item in bioReport?.items ?? [] {
                let itemView = createItemView(for: item)
                itemsStackView.addArrangedSubview(itemView)
            }
            itemsStackView.isHidden = false
            
            // Fade in animation for items
            itemsStackView.alpha = 0
            UIView.animate(withDuration: 0.2, delay: 0.1, options: [.curveEaseOut], animations: {
                self.itemsStackView.alpha = 1.0
            })
        } else {
            // Hide items when collapsed or no items
            itemsStackView.isHidden = true
            itemsStackView.alpha = 1.0
        }
    }
    
    private func createItemView(for item: BioItem) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .clear
        
        // Title label
        let titleLabel = UILabel()
        titleLabel.text = item.title
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = .darkGray
        
        // Normal range label
        let rangeLabel = UILabel()
        rangeLabel.text = "Normal Range - \(item.normalRange)"
        rangeLabel.font = UIFont.systemFont(ofSize: 12)
        rangeLabel.textColor = .lightGray
        
        // Value label with yellow border (like in reference image)
        let valueLabel = PaddingLabel(withInsets: 4, 8, 4, 8)
        valueLabel.text = item.value
        valueLabel.font = UIFont.boldSystemFont(ofSize: 14)
        valueLabel.textColor = .black
        valueLabel.backgroundColor = .white
        valueLabel.layer.borderWidth = 1.0
        valueLabel.layer.borderColor = UIColor.systemYellow.cgColor
        valueLabel.layer.cornerRadius = 4
        valueLabel.clipsToBounds = true
        
        containerView.addSubview(titleLabel)
        containerView.addSubview(rangeLabel)
        containerView.addSubview(valueLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        rangeLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Title label constraints - align with the circle icon above (0pt from container)
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 0),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            
            // Range label constraints - align with title
            rangeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 0),
            rangeLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            rangeLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -8),
            
            // Value label constraints - align with the minus button (0pt from container)
            valueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: 0),
            valueLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            valueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8),
            valueLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 40),
            
            // Container height
            containerView.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        return containerView
    }
    
    private func updateButtonIcon() {
        let isExpanded = bioReport?.isExpanded ?? false
        let iconName = isExpanded ? "minus.circle.fill" : "plus.circle.fill"
        addButton.setImage(UIImage(systemName: iconName), for: .normal)
    }
    
    // MARK: - Actions
    @IBAction func didTapAddButton(_ sender: UIButton) {
        guard var bioReport = bioReport else { return }
        
        // Toggle the expansion state
        bioReport.isExpanded.toggle()
        self.bioReport = bioReport
        
        // Update the UI immediately
        updateButtonIcon()
        configureItemsStackView()
        
        // Notify the delegate for table view animation
        delegate?.bioCellDidTapPlus(self)
    }
}

// Utility padding label used for value pill
final class PaddingLabel: UILabel {
    private let topInset: CGFloat
    private let leftInset: CGFloat
    private let bottomInset: CGFloat
    private let rightInset: CGFloat
    
    init(withInsets top: CGFloat, _ left: CGFloat, _ bottom: CGFloat, _ right: CGFloat) {
        self.topInset = top
        self.leftInset = left
        self.bottomInset = bottom
        self.rightInset = right
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) {
        self.topInset = 0
        self.leftInset = 0
        self.bottomInset = 0
        self.rightInset = 0
        super.init(coder: coder)
    }
    
    override func drawText(in rect: CGRect) {
        let insets = UIEdgeInsets(top: topInset, left: leftInset, bottom: bottomInset, right: rightInset)
        super.drawText(in: rect.inset(by: insets))
    }
    
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + leftInset + rightInset, height: size.height + topInset + bottomInset)
    }
}

