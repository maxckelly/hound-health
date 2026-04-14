import SwiftUI

/// "Kinetic Pulse" design system tokens.
/// See `docs/design.md` for the creative north star and full rules.
enum Theme {
    enum Color {
        // Surfaces (tonal layering — see design.md §4)
        static let surface              = SwiftUI.Color(hex: 0x0E0E0E)
        static let surfaceContainerLow  = SwiftUI.Color(hex: 0x131313)
        static let surfaceContainer     = SwiftUI.Color(hex: 0x1A1919)
        static let surfaceContainerHigh = SwiftUI.Color(hex: 0x201F1F)
        static let surfaceContainerHighest = SwiftUI.Color(hex: 0x262626)
        static let surfaceBright        = SwiftUI.Color(hex: 0x2C2C2C)

        // Brand
        static let primary           = SwiftUI.Color(hex: 0xF3FFCA) // Recovery — Neon Lime
        static let primaryContainer  = SwiftUI.Color(hex: 0xCAFD00)
        static let secondary         = SwiftUI.Color(hex: 0xFF7162) // Strain — Coral
        static let tertiary          = SwiftUI.Color(hex: 0x679CFF) // Sleep — Electric Blue

        // Text / on-colors
        static let onPrimaryFixed    = SwiftUI.Color(hex: 0x0E0E0E)
        static let onSurface         = SwiftUI.Color(hex: 0xEDEAEA)
        static let onSurfaceVariant  = SwiftUI.Color(hex: 0xADAAAA)
        static let outlineVariant    = SwiftUI.Color(hex: 0x484847)
    }
    
    /// Hero gradient for primary CTAs (design.md §2 "Glass & Gradient").
    static let primaryGradient = LinearGradient(
        colors: [Color.primary, Color.primaryContainer],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Color hex helper

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >>  8) & 0xFF) / 255,
            blue:  Double( hex        & 0xFF) / 255,
            opacity: alpha
        )
    }
}
