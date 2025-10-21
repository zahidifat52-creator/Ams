//
//  UIView + Extensions.swift
//  AtheleteMS
//
//  Created by Ifat Zahid on 03/09/25.
//

import UIKit

// MARK: - UIView Style Extensions
extension UIView {
    
    @IBInspectable var cornerRadius: CGFloat {
        get { return layer.cornerRadius }
        set {
            layer.cornerRadius = newValue
            layer.masksToBounds = newValue > 0
        }
    }
    
    @IBInspectable var borderWidth: CGFloat {
        get { return layer.borderWidth }
        set { layer.borderWidth = newValue }
    }
    
    @IBInspectable var borderColor: UIColor? {
        get {
            if let cgColor = layer.borderColor {
                return UIColor(cgColor: cgColor)
            }
            return nil
        }
        set {
            layer.borderColor = newValue?.cgColor
        }
    }
    
    @IBInspectable var shadowRadius: CGFloat {
        get { return layer.shadowRadius }
        set { layer.shadowRadius = newValue }
    }
    
    @IBInspectable var shadowOpacity: Float {
        get { return layer.shadowOpacity }
        set { layer.shadowOpacity = newValue }
    }
    
    @IBInspectable var shadowOffset: CGSize {
        get { return layer.shadowOffset }
        set { layer.shadowOffset = newValue }
    }
    
    @IBInspectable var shadowColor: UIColor? {
        get {
            if let cgColor = layer.shadowColor {
                return UIColor(cgColor: cgColor)
            }
            return nil
        }
        set {
            layer.shadowColor = newValue?.cgColor
        }
    }
}

// MARK: - UITextField Padding
extension UITextField {
    
    @IBInspectable var leftPadding: CGFloat {
        get {
            return leftView?.frame.width ?? 0
        }
        set {
            if newValue > 0 {
                let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: newValue, height: self.frame.height))
                leftView = paddingView
                leftViewMode = .always
            } else {
                leftView = nil
            }
        }
    }
    
    @IBInspectable var rightPadding: CGFloat {
        get {
            return rightView?.frame.width ?? 0
        }
        set {
            if newValue > 0 {
                let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: newValue, height: self.frame.height))
                rightView = paddingView
                rightViewMode = .always
            } else {
                rightView = nil
            }
        }
    }
        
}
//MARK: UILabel Font
extension UILabel {
    @IBInspectable var fontNameCustom: String {
        get {
            return self.font.fontName
        }
        set {
            if let customFont = UIFont(name: newValue, size: self.font.pointSize) {
                self.font = customFont
            }
        }
    }
}




