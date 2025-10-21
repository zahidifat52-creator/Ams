//
//  MacroProgressView.swift
//  AMSApp
//
//  A custom view for displaying macronutrient progress
//

import UIKit

class MacroProgressView: UIView {
    
    // Labels
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let caloriesLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .black
        label.textAlignment = .left
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let valuesLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .black
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Progress bar
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    
    private var progress: CGFloat = 0
    private var progressColor: UIColor = .systemPink
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        backgroundColor = .clear
        
        // Track layer
        trackLayer.fillColor = UIColor.systemGray6.cgColor
        layer.addSublayer(trackLayer)
        
        // Progress layer
        progressLayer.fillColor = progressColor.cgColor
        layer.addSublayer(progressLayer)
        
        addSubview(nameLabel)
        addSubview(caloriesLabel)
        addSubview(valuesLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Name label (top left)
            nameLabel.topAnchor.constraint(equalTo: topAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            
            // Values label (top right)
            valuesLabel.topAnchor.constraint(equalTo: topAnchor),
            valuesLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            // Calories label (below name, left aligned with progress bar level)
            caloriesLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
            caloriesLabel.leadingAnchor.constraint(equalTo: leadingAnchor)
        ])
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateProgressBars()
    }
    
    private func updateProgressBars() {
        // Calculate progress bar position - should be at same vertical level as calories label
        let progressBarY = caloriesLabel.frame.midY - 4 // Center with the kcal text
        let progressBarHeight: CGFloat = 8
        let cornerRadius: CGFloat = 4
        let progressBarStartX = caloriesLabel.frame.maxX + 12 // Start 12pt after kcal label
        let progressBarWidth = bounds.width - progressBarStartX
        
        // Track path
        let trackRect = CGRect(x: progressBarStartX, y: progressBarY, width: progressBarWidth, height: progressBarHeight)
        let trackPath = UIBezierPath(roundedRect: trackRect, cornerRadius: cornerRadius)
        trackLayer.path = trackPath.cgPath
        
        // Progress path
        let filledWidth = progressBarWidth * progress
        let progressRect = CGRect(x: progressBarStartX, y: progressBarY, width: filledWidth, height: progressBarHeight)
        let progressPath = UIBezierPath(roundedRect: progressRect, cornerRadius: cornerRadius)
        progressLayer.path = progressPath.cgPath
    }
    
    func configure(name: String, calories: String, currentValue: String, targetValue: String, progress: CGFloat, color: UIColor) {
        nameLabel.text = name
        caloriesLabel.text = calories
        valuesLabel.text = "\(currentValue)/\(targetValue)"
        self.progress = progress
        self.progressColor = color
        progressLayer.fillColor = color.cgColor
        setNeedsLayout()
    }
}
