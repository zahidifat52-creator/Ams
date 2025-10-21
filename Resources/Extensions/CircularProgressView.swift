//
//  CircularProgressView.swift
//  AMSApp
//
//  A lightweight circular progress view implemented with CAShapeLayer.
//

import UIKit

class CircularProgressView: UIView {

    // Public configurable properties
    var lineWidth: CGFloat = 12 { didSet { updatePaths() } }
    var progressColor: UIColor = .systemTeal { didSet { progressLayer.strokeColor = progressColor.cgColor } }
    var trackColor: UIColor = .systemGray5 { didSet { trackLayer.strokeColor = trackColor.cgColor } }
    /// Angular size of the gap (in radians) to create an open ring (default ≈ 60°)
    var gapAngle: CGFloat = .pi / 3 { didSet { updatePaths() } }
    /// Additional rotation offset (in radians). 0 keeps the gap centered on the right side
    var startAngleOffset: CGFloat = 0 { didSet { updatePaths() } }

    // Progress value from 0.0 to 1.0
    private(set) var progress: CGFloat = 0

    // Layers
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()

    // Center label for percentage text
    private let percentageLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 24, weight: .semibold)
        label.textColor = .white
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

        // Track layer
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = trackColor.cgColor
        trackLayer.lineWidth = lineWidth
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)

        // Progress layer
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = progressColor.cgColor
        progressLayer.lineWidth = lineWidth
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0
        layer.addSublayer(progressLayer)

        addSubview(percentageLabel)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        percentageLabel.frame = bounds
        updatePaths()
    }

    private func updatePaths() {
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - lineWidth / 2

        // Create an open ring with gap positioned on the right side
        // Start from top (-π/2), create gap on right side
        let fullCircle = 2 * CGFloat.pi
        let startAngle: CGFloat = -.pi / 2 + (gapAngle / 2) + startAngleOffset
        let endAngle: CGFloat = startAngle + (fullCircle - gapAngle)

        let ringPath = UIBezierPath(arcCenter: centerPoint,
                                    radius: radius,
                                    startAngle: startAngle,
                                    endAngle: endAngle,
                                    clockwise: true)

        trackLayer.path = ringPath.cgPath
        trackLayer.lineWidth = lineWidth
        trackLayer.strokeStart = 0
        trackLayer.strokeEnd = 1

        progressLayer.path = ringPath.cgPath
        progressLayer.lineWidth = lineWidth
        progressLayer.strokeStart = 0
        progressLayer.strokeEnd = progress
    }

    func setProgress(_ value: CGFloat, animated: Bool = true, duration: TimeInterval = 0.6) {
        let clamped = max(0, min(1, value))
        progress = clamped
        percentageLabel.text = String(format: "%.0f%%", clamped * 100)

        if animated {
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = progressLayer.presentation()?.strokeEnd ?? progressLayer.strokeEnd
            animation.toValue = clamped
            animation.duration = duration
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            progressLayer.strokeEnd = clamped
            progressLayer.add(animation, forKey: "progress")
        } else {
            progressLayer.strokeEnd = clamped
        }
    }
}


