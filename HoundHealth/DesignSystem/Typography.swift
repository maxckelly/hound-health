import SwiftUI

/// Typography scale from the Kinetic Pulse design system.
/// See `docs/design.md` §3 "Typography: Editorial Precision".
///
/// All styles use the system font (maps to SF Pro / Inter when installed).
/// Tracking values follow the design spec: display sizes tighten by -2%,
/// labels widen by +5%.
extension Theme {
    enum Text {
        // MARK: Display — massive metric readouts ("120 BPM", "87 Recovery")

        /// 56pt bold, -2% tracking. Hero metrics and scores.
        static let displayLarge  = Font.system(size: 56, weight: .bold, design: .rounded)
        /// 44pt bold, -2% tracking. Secondary metric readouts.
        static let displayMedium = Font.system(size: 44, weight: .bold, design: .rounded)

        // MARK: Headline — section headers ("Last 24 Hours")

        /// 24pt semibold. Section headings.
        static let headline = Font.system(size: 24, weight: .semibold)

        // MARK: Title — card titles

        /// 18pt semibold. Card and sheet titles.
        static let titleMedium = Font.system(size: 18, weight: .semibold)
        /// 16pt semibold. Smaller card titles.
        static let titleSmall  = Font.system(size: 16, weight: .semibold)

        // MARK: Body — readable content

        /// 15pt regular. Primary body text.
        static let body = Font.system(size: 15, weight: .regular)
        /// 15pt semibold. Emphasized body text.
        static let bodyBold = Font.system(size: 15, weight: .semibold)

        // MARK: Caption

        /// 13pt regular. Supporting text, timestamps.
        static let caption = Font.system(size: 13, weight: .regular)

        // MARK: Label — units, micro-copy ("BPM", "KCAL")

        /// 11pt semibold. Uppercase with +5% tracking applied via modifier.
        static let label = Font.system(size: 11, weight: .semibold)
    }
}

// MARK: - Tracking constants

extension Theme.Text {
    /// -2% tracking for display sizes (design.md §3).
    static let displayTracking: CGFloat = -2
    /// +5% tracking for labels (design.md §3).
    static let labelTracking: CGFloat = 0.55
}

// MARK: - Convenience view modifiers

extension View {
    /// Apply display-large style with proper tracking.
    func displayLargeStyle() -> some View {
        self
            .font(Theme.Text.displayLarge)
            .tracking(Theme.Text.displayTracking)
    }

    /// Apply display-medium style with proper tracking.
    func displayMediumStyle() -> some View {
        self
            .font(Theme.Text.displayMedium)
            .tracking(Theme.Text.displayTracking)
    }

    /// Apply label style with uppercase + widened tracking.
    func labelStyle() -> some View {
        self
            .font(Theme.Text.label)
            .tracking(Theme.Text.labelTracking)
            .textCase(.uppercase)
    }
}
