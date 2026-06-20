import SwiftUI

// MARK: - Build Fence design system
// Dark-navy-dominant construction palette. Colors adapt to light/dark so that
// switching the theme via .preferredColorScheme repaints the entire app.

enum Theme {

    // Helper: build a color that differs between light and dark appearances.
    private static func dynamic(light: UInt, dark: UInt) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light)
        })
    }

    // Fixed brand color (same in both schemes).
    private static func fixed(_ rgb: UInt) -> Color { Color(UIColor(rgb: rgb)) }

    // MARK: Backgrounds
    static let bg        = dynamic(light: 0xEEF3FA, dark: 0x0E1B2C)
    static let bgDepth   = dynamic(light: 0xE3EBF5, dark: 0x091322)
    static let bgSoft    = dynamic(light: 0xF6F9FD, dark: 0x14253A)

    // MARK: Cards
    static let card       = dynamic(light: 0xFFFFFF, dark: 0x18293F)
    static let cardAlt    = dynamic(light: 0xE7F0FB, dark: 0x1E3047)
    static let cardHover  = dynamic(light: 0xDBE9F7, dark: 0x243952)
    static let cardBorder = dynamic(light: 0xC6D8ED, dark: 0x2C3F66)

    // MARK: Brand accents (consistent across schemes)
    static let primary       = fixed(0xF87A1B)   // orange — main actions, posts
    static let primaryActive = fixed(0xE1650A)
    static let primaryGlow   = fixed(0xFF9A4D)
    static let secondary     = fixed(0xF4C32C)   // yellow — secondary, concrete
    static let secondaryGlow = fixed(0xFFD964)

    // MARK: Domain colors
    static let line     = fixed(0x4DA3F0)         // fence line / blue
    static let post     = fixed(0xF87A1B)         // posts
    static let concrete = fixed(0xF4C32C)         // concrete
    static let gate     = fixed(0xFF9A4D)         // gates

    // MARK: Status
    static let ok        = fixed(0x38C172)
    static let inProgress = fixed(0x4DA3F0)
    static let attention = fixed(0xF4C32C)
    static let defect    = fixed(0xEF4444)

    // MARK: Text (on cards)
    static let textPrimary   = dynamic(light: 0x102A4A, dark: 0xEAF1FF)
    static let textSecondary = dynamic(light: 0x44587A, dark: 0xA9BCDC)
    static let textMuted     = dynamic(light: 0x8AA0BE, dark: 0x647499)

    // Title text on the dark background (always light).
    static let titleOnBg = dynamic(light: 0x102A4A, dark: 0xFFFFFF)

    static let divider = Color(red: 120/255, green: 170/255, blue: 255/255).opacity(0.14)

    // Gradients
    static var bgGradient: LinearGradient {
        LinearGradient(colors: [bgSoft, bgDepth], startPoint: .top, endPoint: .bottom)
    }
    static var primaryGradient: LinearGradient {
        LinearGradient(colors: [primaryGlow, primary], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var lineGradient: LinearGradient {
        LinearGradient(colors: [line.opacity(0.9), Color(UIColor(rgb: 0x2E7BD6))], startPoint: .leading, endPoint: .trailing)
    }
}

// MARK: - UIColor hex helper
extension UIColor {
    convenience init(rgb: UInt) {
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
