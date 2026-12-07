import UIKit

extension UIColor {
    // Theme Primary & Secondary Colors
    static let primaryBrand = UIColor(red: 0.12, green: 0.53, blue: 0.90, alpha: 1.0) // Modern Vibrant Blue
    static let secondaryBrand = UIColor(red: 0.08, green: 0.20, blue: 0.38, alpha: 1.0) // Deep Navy
    static let accentOrange = UIColor(red: 1.00, green: 0.45, blue: 0.00, alpha: 1.0)
    static let successGreen = UIColor(red: 0.16, green: 0.72, blue: 0.42, alpha: 1.0)
    static let dangerRed = UIColor(red: 0.92, green: 0.26, blue: 0.21, alpha: 1.0)
    static let warningYellow = UIColor(red: 0.98, green: 0.73, blue: 0.02, alpha: 1.0)
    
    // Backgrounds & Surface
    static let appBackground = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor(red: 0.07, green: 0.08, blue: 0.10, alpha: 1.0) : UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1.0)
    }
    
    static let cardBackground = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 1.0) : UIColor.white
    }
    
    static let textPrimary = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor.white : UIColor(red: 0.10, green: 0.12, blue: 0.15, alpha: 1.0)
    }
    
    static let textSecondary = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor(red: 0.70, green: 0.73, blue: 0.78, alpha: 1.0) : UIColor(red: 0.45, green: 0.49, blue: 0.56, alpha: 1.0)
    }
    
    static let borderLight = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark ? UIColor(red: 0.20, green: 0.23, blue: 0.28, alpha: 1.0) : UIColor(red: 0.90, green: 0.92, blue: 0.95, alpha: 1.0)
    }
    
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        var cString: String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if cString.hasPrefix("#") { cString.remove(at: cString.startIndex) }
        
        var rgbValue: UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)
        
        self.init(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: alpha
        )
    }
}
