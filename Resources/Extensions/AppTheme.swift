//
//  AppTheme.swift
//  AMSApp
//
//  Created by Assistant on 08/10/25.
//

import UIKit

// MARK: - App Theme Colors & Styles
struct AppTheme {
    
    // MARK: - Primary Colors
    static let primaryColor = UIColor(red: 0, green: 1, blue: 0.898, alpha: 1) // Cyan/Turquoise
    static let secondaryColor = UIColor(red: 0.525, green: 0.667, blue: 0.227, alpha: 1) // Green
    static let accentColor = UIColor(red: 0.247, green: 0.380, blue: 0.557, alpha: 1) // Blue #3F618E
    
    // MARK: - Status Colors
    static let successColor = UIColor(red: 0.337, green: 0.898, blue: 0.486, alpha: 1) // Green #56E57C
    static let warningColor = UIColor(red: 0.910, green: 0.812, blue: 0.337, alpha: 1) // Yellow #E8CF56
    static let errorColor = UIColor(red: 0.988, green: 0.380, blue: 0.380, alpha: 1) // Red #FC6161
    
    // MARK: - Neutral Colors
    static let backgroundColor = UIColor.white
    static let textPrimaryColor = UIColor.black
    static let textSecondaryColor = UIColor.lightGray
    static let borderColor = UIColor(red: 0.882, green: 0.882, blue: 0.882, alpha: 1) // #E1E1E1
    
    // MARK: - Loading Indicator
    static let loadingIndicatorColor = primaryColor
    static let loadingOverlayColor = UIColor.black.withAlphaComponent(0.3)
    
    // MARK: - Gradients
    static func primaryGradientColors() -> [CGColor] {
        return [
            primaryColor.cgColor,
            secondaryColor.cgColor
        ]
    }
    
    // MARK: - Fonts (if needed)
    static func font(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: weight)
    }
}

// MARK: - UIColor Extension for Hex Support
extension UIColor {
    
    /// Initialize UIColor from hex string
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        let length = hexSanitized.count
        let r, g, b, a: CGFloat
        
        if length == 6 {
            r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
            g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
            b = CGFloat(rgb & 0x0000FF) / 255.0
            a = 1.0
        } else if length == 8 {
            r = CGFloat((rgb & 0xFF000000) >> 24) / 255.0
            g = CGFloat((rgb & 0x00FF0000) >> 16) / 255.0
            b = CGFloat((rgb & 0x0000FF00) >> 8) / 255.0
            a = CGFloat(rgb & 0x000000FF) / 255.0
        } else {
            return nil
        }
        
        self.init(red: r, green: g, blue: b, alpha: a)
    }
    
    /// Convert UIColor to hex string
    var hexString: String {
        guard let components = cgColor.components, components.count >= 3 else {
            return "#000000"
        }
        
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        
        return String(format: "#%02lX%02lX%02lX",
                     lroundf(r * 255),
                     lroundf(g * 255),
                     lroundf(b * 255))
    }
}



