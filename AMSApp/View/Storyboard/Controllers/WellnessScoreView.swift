//
//  WellnessScoreView.swift
//  AMSApp
//
//  A circular wellness score indicator with three color zones (green, yellow, red)
//

import UIKit

class WellnessScoreView: UIView {
    
    // Public configurable properties
    var lineWidth: CGFloat = 12 { didSet { updatePaths() } }
    
    // Score value from 0 to 100
    private(set) var score: CGFloat = 0
    
    // Layers for the three color segments
    private let greenLayer = CAShapeLayer()
    private let yellowLayer = CAShapeLayer()
    private let redLayer = CAShapeLayer()
    private let indicatorLayer = CAShapeLayer() // White circle indicator
    
    // Center labels
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 9, weight: .regular)
        label.textColor = .lightGray
        label.text = "Regular Records"
        label.numberOfLines = 1
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }()
    
    private let scoreLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .black
        label.numberOfLines = 1
        return label
    }()
    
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
        
        // Setup color layers (yellow left -> green middle -> red right)
        setupColorLayer(yellowLayer, color: UIColor(red: 0.910, green: 0.812, blue: 0.337, alpha: 1)) // #E8CF56
        setupColorLayer(greenLayer, color: UIColor(red: 0.337, green: 0.898, blue: 0.486, alpha: 1)) // #56E57C
        setupColorLayer(redLayer, color: UIColor(red: 0.988, green: 0.380, blue: 0.380, alpha: 1)) // #FC6161
        
        // Setup indicator (white circle with #3F618E border)
        indicatorLayer.fillColor = UIColor(red: 1, green: 1, blue: 1, alpha: 1).cgColor // #FFFFFF
        indicatorLayer.strokeColor = UIColor(red: 0.247, green: 0.380, blue: 0.557, alpha: 1).cgColor // #3F618E
        indicatorLayer.lineWidth = 2
        indicatorLayer.shadowColor = UIColor.black.cgColor
        indicatorLayer.shadowOpacity = 0.2
        indicatorLayer.shadowOffset = CGSize(width: 0, height: 2)
        indicatorLayer.shadowRadius = 3
        layer.addSublayer(indicatorLayer)
        
        addSubview(titleLabel)
        addSubview(scoreLabel)
    }
    
    private func setupColorLayer(_ shapeLayer: CAShapeLayer, color: UIColor) {
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = color.cgColor
        shapeLayer.lineWidth = lineWidth
        shapeLayer.lineCap = .round
        layer.addSublayer(shapeLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let labelWidth: CGFloat = 100
        
        // Position labels in the center of the circle
        titleLabel.frame = CGRect(x: centerPoint.x - labelWidth/2,
                                  y: centerPoint.y - 18,
                                  width: labelWidth,
                                  height: 14)
        
        scoreLabel.frame = CGRect(x: centerPoint.x - labelWidth/2,
                                  y: centerPoint.y + 2,
                                  width: labelWidth,
                                  height: 35)
        
        updatePaths()
    }
    
    private func updatePaths() {
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - lineWidth / 2 - 3
        
        // Define angles for three segments matching reference image
        // Starting from LEFT going clockwise: Yellow -> Green (bottom) -> Red (right)
        // Yellow: 0.75π to 1.25π (-135° to -45°) - LEFT side
        // Green: 1.25π to 1.75π (-45° to 45°) - BOTTOM
        // Red: 1.75π to 2.25π (45° to 135°) - RIGHT side
        
        let yellowStartAngle: CGFloat = .pi * 0.75      // -135° (top-left)
        let yellowEndAngle: CGFloat = .pi * 1.25        // -45° (bottom-left)
        
        let greenStartAngle: CGFloat = .pi * 1.25       // -45° (bottom-left)
        let greenEndAngle: CGFloat = .pi * 1.75         // 45° (bottom-right)
        
        let redStartAngle: CGFloat = .pi * 1.75         // 45° (bottom-right)
        let redEndAngle: CGFloat = .pi * 2.25           // 135° (top-right)
        
        // Create paths for each segment
        let yellowPath = UIBezierPath(arcCenter: centerPoint,
                                      radius: radius,
                                      startAngle: yellowStartAngle,
                                      endAngle: yellowEndAngle,
                                      clockwise: true)
        yellowLayer.path = yellowPath.cgPath
        yellowLayer.lineWidth = lineWidth
        
        let greenPath = UIBezierPath(arcCenter: centerPoint,
                                     radius: radius,
                                     startAngle: greenStartAngle,
                                     endAngle: greenEndAngle,
                                     clockwise: true)
        greenLayer.path = greenPath.cgPath
        greenLayer.lineWidth = lineWidth
        
        let redPath = UIBezierPath(arcCenter: centerPoint,
                                   radius: radius,
                                   startAngle: redStartAngle,
                                   endAngle: redEndAngle,
                                   clockwise: true)
        redLayer.path = redPath.cgPath
        redLayer.lineWidth = lineWidth
    }
    
    func setScore(_ value: CGFloat, animated: Bool = true, duration: TimeInterval = 1.0) {
        let clamped = max(0, min(100, value))
        score = clamped
        scoreLabel.text = String(format: "%.0f°", clamped)
        
        // Force layout if bounds are available
        if bounds.width > 0 && bounds.height > 0 {
            updateIndicatorPosition(score: clamped, animated: animated, duration: duration)
        }
    }
    
    private func updateIndicatorPosition(score: CGFloat, animated: Bool, duration: TimeInterval) {
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - lineWidth / 2 - 3
        
        // Map score (0-100) to angle range (0.75π to 2.25π = 270° arc)
        let totalArc: CGFloat = .pi * 1.5  // 270 degrees
        let startAngle: CGFloat = .pi * 0.75
        let scoreAngle = startAngle + (score / 100.0) * totalArc
        
        // Calculate indicator position
        let indicatorX = centerPoint.x + radius * cos(scoreAngle)
        let indicatorY = centerPoint.y + radius * sin(scoreAngle)
        
        // Create indicator circle path - 10pt diameter (5pt radius)
        let indicatorRadius: CGFloat = 5
        let indicatorPath = UIBezierPath(arcCenter: CGPoint(x: indicatorX, y: indicatorY),
                                         radius: indicatorRadius,
                                         startAngle: 0,
                                         endAngle: .pi * 2,
                                         clockwise: true)
        
        if animated {
            let animation = CABasicAnimation(keyPath: "path")
            animation.duration = duration
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            indicatorLayer.add(animation, forKey: "path")
        }
        
        indicatorLayer.path = indicatorPath.cgPath
    }
}
