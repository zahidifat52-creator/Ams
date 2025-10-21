//
//  CaloriesProgressView.swift
//  AMSApp
//
//  A custom progress bar for calories tracking
//

import UIKit

class CaloriesProgressView: UIView {
    
    // Progress value from 0.0 to 1.0
    private(set) var progress: CGFloat = 0
    
    // Layers
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    
    // Labels for min and max values
    private let minLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = UIColor(red: 0.404, green: 0.404, blue: 0.404, alpha: 1) // #676767
        label.text = "0"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let maxLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .right
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = UIColor(red: 0.404, green: 0.404, blue: 0.404, alpha: 1) // #676767
        label.text = "2000"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Colors
    var trackColor: UIColor = UIColor.white.withAlphaComponent(0.3) {
        didSet { trackLayer.fillColor = trackColor.cgColor }
    }
    
    var progressColor: UIColor = UIColor(red: 0.4, green: 0.6, blue: 0.3, alpha: 1) {
        didSet { progressLayer.fillColor = progressColor.cgColor }
    }
    
    var progressCornerRadius: CGFloat = 8 {
        didSet { updateLayers() }
    }
    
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
        
        // Track layer (background)
        trackLayer.fillColor = trackColor.cgColor
        layer.addSublayer(trackLayer)
        
        // Progress layer (filled part)
        progressLayer.fillColor = progressColor.cgColor
        layer.addSublayer(progressLayer)
        
        // Add labels
        addSubview(minLabel)
        addSubview(maxLabel)
        
        // Setup label constraints
        NSLayoutConstraint.activate([
            minLabel.topAnchor.constraint(equalTo: bottomAnchor, constant: 4),
            minLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            
            maxLabel.topAnchor.constraint(equalTo: bottomAnchor, constant: 4),
            maxLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateLayers()
    }
    
    private func updateLayers() {
        // Track path (full width)
        let trackPath = UIBezierPath(roundedRect: bounds, cornerRadius: progressCornerRadius)
        trackLayer.path = trackPath.cgPath
        
        // Progress path (partial width based on progress)
        let progressWidth = bounds.width * progress
        let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: bounds.height)
        let progressPath = UIBezierPath(roundedRect: progressRect, cornerRadius: progressCornerRadius)
        progressLayer.path = progressPath.cgPath
    }
    
    func setProgress(_ value: CGFloat, animated: Bool = true, duration: TimeInterval = 0.8) {
        let clamped = max(0, min(1, value))
        progress = clamped
        
        let progressWidth = bounds.width * clamped
        let progressRect = CGRect(x: 0, y: 0, width: progressWidth, height: bounds.height)
        let progressPath = UIBezierPath(roundedRect: progressRect, cornerRadius: progressCornerRadius)
        
        if animated {
            let animation = CABasicAnimation(keyPath: "path")
            animation.fromValue = progressLayer.path
            animation.toValue = progressPath.cgPath
            animation.duration = duration
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            progressLayer.add(animation, forKey: "progress")
        }
        
        progressLayer.path = progressPath.cgPath
    }
}
