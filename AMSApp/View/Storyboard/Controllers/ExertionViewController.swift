//
//  ExertionViewController.swift
//  AMSApp
//
//  Created by Ifat Zahid  on 13/10/25.
//

import UIKit

protocol ExertionViewControllerDelegate: AnyObject {
    func exertionViewController(_ controller: ExertionViewController, didSelectRate rate: Int)
}

class ExertionViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!
    
    // MARK: - Properties
    weak var delegate: ExertionViewControllerDelegate?
    var selectedRate: Int?
    
    private let exertionLevels = [
        (rate: 10, description: "Maximum Effort", emoji: "Dizzy_Face", color: UIColor(hex: "#FF8B8B")),
        (rate: 9, description: "Extremely Hard", emoji: "anger", color: UIColor(hex: "#FFAAAA")),
        (rate: 8, description: "Very Hard", emoji: "Fearful", color: UIColor(hex: "#FEC166")),
        (rate: 7, description: "Hard", emoji: "Fearful", color: UIColor(hex: "#FECC82")),
        (rate: 6, description: "Moderate", emoji: "emoji1", color: UIColor(hex: "#FFFF8B")),
        (rate: 5, description: "Easy", emoji: "happy", color: UIColor(hex: "#FFFF8B")),
        (rate: 4, description: "Very Easy", emoji: "sunglass", color: UIColor(hex: "#A9EF74")),
        (rate: 3, description: "Incredibly Easy", emoji: "sunglass", color: UIColor(hex: "#A9EF74")),
        (rate: 2, description: "Little Effort", emoji: "happy", color: UIColor(hex: "#BDF890")),
        (rate: 1, description: "No Effort", emoji: "happy", color: UIColor(hex: "#BDF890"))
    ]
    
    private var hasAddedHeader = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Ensure the view is properly configured when it appears
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // Safely configure title label
        if let titleLabel = titleLabel {
            titleLabel.text = "Rate of Perceived Exertion"
            titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        }
        
        // Safely configure close button
        if let closeButton = closeButton {
            closeButton.setTitle("✕", for: .normal)
            closeButton.setTitleColor(.black, for: .normal)
            closeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        }
    }
    
    private func setupTableView() {
        guard let tableView = tableView else {
            print("Warning: TableView outlet is not connected")
            return
        }
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.layer.cornerRadius = 14
        tableView.clipsToBounds = true
        tableView.backgroundColor = .clear
        tableView.tableFooterView = UIView(frame: .zero)
        
        // Register cells
        tableView.register(ExertionTableViewCell.self, forCellReuseIdentifier: "ExertionCell")
        tableView.register(ExertionHeaderCell.self, forCellReuseIdentifier: "ExertionHeaderCell")
    }
    
    private func setupTableViewHeader() {}
    
    @IBAction func closeButtonTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension ExertionViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return exertionLevels.count + 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let header = tableView.dequeueReusableCell(withIdentifier: "ExertionHeaderCell", for: indexPath) as! ExertionHeaderCell
            header.configure()
            return header
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: "ExertionCell", for: indexPath) as! ExertionTableViewCell
        let exertion = exertionLevels[indexPath.row - 1]
        cell.configure(with: exertion as! (rate: Int, description: String, emoji: String, color: UIColor))
        if let selected = selectedRate, selected == exertion.rate { cell.setSelected(true, animated: false) }
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ExertionViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 0 { return }
        let exertion = exertionLevels[indexPath.row - 1]
        selectedRate = exertion.rate
        
        // Notify delegate
        delegate?.exertionViewController(self, didSelectRate: exertion.rate)
        
        // Dismiss after selection
        dismiss(animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return indexPath.row == 0 ? 40 : 64
    }
}

// MARK: - Custom Table View Cell
class ExertionTableViewCell: UITableViewCell {
    
    private let containerView = UIView()
    private let rateLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let emojiImageView = UIImageView()
    private let stackView = UIStackView()
    private let gradientLayer = CAGradientLayer()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }
    
    private func setupCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // Container view spans full width of table card; no side gaps
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.layer.cornerRadius = 0
        containerView.layer.masksToBounds = true
        
        // Rate label
        rateLabel.font = UIFont.boldSystemFont(ofSize: 14)
        rateLabel.textAlignment = .center
        rateLabel.textColor = .label
        
        // Description label
        descriptionLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        descriptionLabel.textColor = .label
        
        // Emoji image view
        emojiImageView.contentMode = .scaleAspectFit
        
        // Stack view
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        stackView.addArrangedSubview(rateLabel)
        stackView.addArrangedSubview(descriptionLabel)
        stackView.addArrangedSubview(emojiImageView)
        
        containerView.addSubview(stackView)
        contentView.addSubview(containerView)
        
        // Constraints
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            stackView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10),
            
            rateLabel.widthAnchor.constraint(equalToConstant: 50),
            emojiImageView.widthAnchor.constraint(equalToConstant: 30),
            emojiImageView.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    func configure(with exertion: (rate: Int, description: String, emoji: String, color: UIColor)) {
        rateLabel.text = String(format: "%02d", exertion.rate)
        descriptionLabel.text = exertion.description
        // Use flat color to match provided palette
        gradientLayer.removeFromSuperlayer()
        containerView.backgroundColor = exertion.color
        
        // Set emoji image
        if let image = UIImage(named: exertion.emoji) {
            emojiImageView.image = image
        } else {
            // Fallback to text emoji if image not found
            emojiImageView.image = nil
            // You can add text-based emojis here as fallback
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        containerView.layer.borderWidth = selected ? 2 : 0
        containerView.layer.borderColor = selected ? UIColor.black.cgColor : UIColor.clear.cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }
}

// MARK: - Header Row Cell
class ExertionHeaderCell: UITableViewCell {
    private let containerView = UIView()
    private let stackView = UIStackView()
    private let rateLabel = UILabel()
    private let feelsLabel = UILabel()
    private let exertionLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        selectionStyle = .none

        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .black
        containerView.layer.cornerRadius = 0
        containerView.layer.masksToBounds = false

        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false

        rateLabel.text = "Rate"
        rateLabel.font = UIFont.boldSystemFont(ofSize: 16)
        rateLabel.textAlignment = .center
        rateLabel.textColor = .white

        feelsLabel.text = "How it Feels"
        feelsLabel.font = UIFont.boldSystemFont(ofSize: 16)
        feelsLabel.textAlignment = .left
        feelsLabel.textColor = .white

        exertionLabel.text = "Perceived Exertion"
        exertionLabel.font = UIFont.boldSystemFont(ofSize: 16)
        exertionLabel.textAlignment = .right
        exertionLabel.textColor = .white
        exertionLabel.setContentHuggingPriority(.required, for: .horizontal)
        exertionLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        stackView.addArrangedSubview(rateLabel)
        stackView.addArrangedSubview(feelsLabel)
        stackView.addArrangedSubview(exertionLabel)

        containerView.addSubview(stackView)
        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 6),
            stackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -6),

            rateLabel.widthAnchor.constraint(equalToConstant: 50)
        ])
    }

    func configure() {}
}
