//
//  GradientView.swift
//  AtheleteMS
//
//  Created by Ifat Zahid on 16/09/25.
//


import UIKit

@IBDesignable
class GradientView: UIView {
    
    @IBInspectable var startColor: UIColor = UIColor.clear {
        didSet { updateGradient() }
    }
    
    @IBInspectable var endColor: UIColor = UIColor.clear {
        didSet { updateGradient() }
    }
    
    @IBInspectable var startPointX: CGFloat = 0.5 {
        didSet { updateGradient() }
    }
    
    @IBInspectable var startPointY: CGFloat = 0.0 {
        didSet { updateGradient() }
    }
    
    @IBInspectable var endPointX: CGFloat = 0.5 {
        didSet { updateGradient() }
    }
    
    @IBInspectable var endPointY: CGFloat = 1.0 {
        didSet { updateGradient() }
    }
    
    @IBInspectable var gradientDirection: Int = 1 {
        didSet {
            switch gradientDirection {
            case 0: // Horizontal
                startPointX = 0.0; startPointY = 0.5
                endPointX = 1.0; endPointY = 0.5
            case 1: // Vertical
                startPointX = 0.5; startPointY = 0.0
                endPointX = 0.5; endPointY = 1.0
            case 2: // Diagonal
                startPointX = 0.0; startPointY = 0.0
                endPointX = 1.0; endPointY = 1.0
            default: break
            }
            updateGradient()
        }
    }
    
    private var gradientLayer: CAGradientLayer?
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }
    
    private func updateGradient() {
        gradientLayer?.removeFromSuperlayer()
        
        guard startColor != UIColor.clear && endColor != UIColor.clear else { return }
        
        let gradient = CAGradientLayer()
        gradient.colors = [startColor.cgColor, endColor.cgColor]
        gradient.startPoint = CGPoint(x: startPointX, y: startPointY)
        gradient.endPoint = CGPoint(x: endPointX, y: endPointY)
        gradient.frame = bounds
        
        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
}
