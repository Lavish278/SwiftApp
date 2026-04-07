// AppTheme.swift
// ProfileManagerApp
// Centralized design tokens for consistent UI

import UIKit

// MARK: - App Theme (Design System)
enum AppTheme {

    // MARK: Colors
    enum Colors {
        // Primary gradient colors
        static let gradientStart  = UIColor(hex: "#4F46E5")   // Indigo
        static let gradientEnd    = UIColor(hex: "#7C3AED")   // Violet

        // Accent
        static let accent         = UIColor(hex: "#818CF8")   // Light indigo

        // Backgrounds
        static let background     = UIColor(hex: "#F8F7FF")   // Soft lavender white
        static let cardBackground = UIColor.white
        static let cellBackground = UIColor.white

        // Text
        static let primaryText    = UIColor(hex: "#1E1B4B")   // Deep indigo
        static let secondaryText  = UIColor(hex: "#6B7280")   // Gray
        static let inverseText    = UIColor.white

        // System
        static let separator      = UIColor(hex: "#E5E7EB")
        static let shadow         = UIColor(hex: "#4F46E5").withAlphaComponent(0.15)
    }

    // MARK: Fonts
    enum Fonts {
        static func title(size: CGFloat = 24) -> UIFont {
            UIFont.systemFont(ofSize: size, weight: .bold)
        }
        static func subtitle(size: CGFloat = 16) -> UIFont {
            UIFont.systemFont(ofSize: size, weight: .semibold)
        }
        static func body(size: CGFloat = 14) -> UIFont {
            UIFont.systemFont(ofSize: size, weight: .regular)
        }
        static func caption(size: CGFloat = 12) -> UIFont {
            UIFont.systemFont(ofSize: size, weight: .medium)
        }
    }

    // MARK: Dimensions
    enum Dimensions {
        static let cornerRadius: CGFloat = 16
        static let cardPadding: CGFloat  = 16
        static let cellHeight: CGFloat   = 88
        static let avatarSmall: CGFloat  = 56
        static let avatarLarge: CGFloat  = 120
    }

    // MARK: Shadows
    static func applyShadow(to view: UIView,
                            opacity: Float = 0.15,
                            radius: CGFloat = 12,
                            offset: CGSize = CGSize(width: 0, height: 4)) {
        view.layer.shadowColor   = Colors.shadow.cgColor
        view.layer.shadowOpacity = opacity
        view.layer.shadowRadius  = radius
        view.layer.shadowOffset  = offset
        view.layer.masksToBounds = false
    }

    // MARK: Gradient Layer
    static func makeGradientLayer(frame: CGRect,
                                  start: UIColor = Colors.gradientStart,
                                  end: UIColor = Colors.gradientEnd) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = [start.cgColor, end.cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint   = CGPoint(x: 1, y: 1)
        return gradient
    }
}

// MARK: - UIColor Hex Extension
extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255
        let g = CGFloat((rgb & 0x00FF00) >> 8)  / 255
        let b = CGFloat(rgb & 0x0000FF)          / 255

        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}

// MARK: - UIView Convenience Extensions
extension UIView {
    func addGradientBackground(start: UIColor = AppTheme.Colors.gradientStart,
                                end: UIColor   = AppTheme.Colors.gradientEnd) {
        // Remove old gradient layers first
        layer.sublayers?.filter { $0 is CAGradientLayer }.forEach { $0.removeFromSuperlayer() }
        let gradient = AppTheme.makeGradientLayer(frame: bounds, start: start, end: end)
        layer.insertSublayer(gradient, at: 0)
    }

    func makeCircular() {
        layer.cornerRadius  = min(bounds.width, bounds.height) / 2
        layer.masksToBounds = true
    }

    func applyCard() {
        backgroundColor      = AppTheme.Colors.cardBackground
        layer.cornerRadius   = AppTheme.Dimensions.cornerRadius
        layer.masksToBounds  = false
        AppTheme.applyShadow(to: self)
    }

    // Animate a "pop" on tap
    func animateTap(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.1,
                       animations: { self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95) },
                       completion: { _ in
                           UIView.animate(withDuration: 0.1,
                                          animations: { self.transform = .identity },
                                          completion: { _ in completion?() })
                       })
    }
}

// MARK: - UIButton Gradient Helper
extension UIButton {
    func applyGradient() {
        layoutIfNeeded()
        let gradient = AppTheme.makeGradientLayer(frame: bounds)
        gradient.cornerRadius = layer.cornerRadius
        layer.insertSublayer(gradient, at: 0)
        setTitleColor(.white, for: .normal)
    }
}
