import Foundation

/// Spacing and corner radius scales from the Kinetic Pulse design system.
/// See `docs/design.md` §4 and §5.
extension Theme {
    /// Consistent spacing scale used for padding, gaps, and margins.
    enum Spacing {
        /// 4pt — tight inline gaps.
        static let xs: CGFloat = 4
        /// 8pt — compact element spacing.
        static let sm: CGFloat = 8
        /// 12pt — default inner padding.
        static let md: CGFloat = 12
        /// 16pt — standard section gap.
        static let lg: CGFloat = 16
        /// 24pt — generous section separation.
        static let xl: CGFloat = 24
        /// 32pt — major content blocks.
        static let xxl: CGFloat = 32
    }

    /// Corner radius scale.
    enum Radius {
        /// 4pt — inputs, small containers (design.md §5 "sm").
        static let sm: CGFloat = 4
        /// 12pt — interactive cards (design.md §5 "md" / 0.75rem).
        static let md: CGFloat = 12
        /// 16pt — larger containers.
        static let lg: CGFloat = 16
        /// Full pill / circle.
        static let full: CGFloat = 9999
    }
}
