import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum AppColors {
    static let background = Color(hex: 0xF7F1EC)
    static let warmCream = Color(hex: 0xFBF6F0)
    static let cardCream = Color(hex: 0xFDFBF7)
    static let surface = background

    static let textPrimary = Color(hex: 0x8B5E3C)
    static let textSecondary = Color(hex: 0x9A5B5B)
    static let textBrown = Color(hex: 0x6D4C41)
    static let textDarkBrown = Color(hex: 0x5D4037)
    static let textMutedBrown = Color(hex: 0x8D6E63)

    static let primary = Color(hex: 0xF0932B)
    static let accentOrange = Color(hex: 0xFF9800)
    static let scoreOrange = Color(hex: 0xE65100)
    static let disabled = Color(hex: 0xB0B0B0)

    static let progressBg = Color(hex: 0xE0E0E0)
    static let progressFill = Color(hex: 0xF0932B)

    static let icon = Color(hex: 0x8B5E3C)
    static let logo = Color(hex: 0xF0932B)
    static let catHead = Color(hex: 0xF0932B)

    static let regionColors: [Color] = [
        Color(hex: 0xE5BB43), // Gold
        Color(hex: 0xF8B4D0), // Pink
        Color(hex: 0x6BBBE8), // Sky Blue
        Color(hex: 0xA9D893), // Mint Green
        Color(hex: 0xC3A6F5), // Lavender
        Color(hex: 0xF4A76B), // Peach
        Color(hex: 0x6ECFC3), // Teal
        Color(hex: 0xE88FA0), // Rose
        Color(hex: 0xF5E27A), // Butter
    ]
}
