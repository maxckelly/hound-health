import SwiftUI

/// Branded text field style matching the Kinetic Pulse design system.
/// See `docs/design.md` §5 "High-Performance Inputs".
///
/// - No bottom line (design rule).
/// - `surfaceContainerLow` background at rest, `surfaceContainerHigh` on focus.
/// - Label shifts to `primary` on focus.
/// - Small corner radius (not capsule — inputs are rectangular-ish).
///
/// Usage:
///
///     TextField("Email", text: $email)
///         .textFieldStyle(.houndField)
///
struct HoundTextFieldStyle: TextFieldStyle {
    @FocusState private var isFocused: Bool

    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(Theme.Text.body)
            .foregroundStyle(Theme.Color.onSurface)
            .focused($isFocused)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .background(
                isFocused
                    ? Theme.Color.surfaceContainerHigh
                    : Theme.Color.surfaceContainerLow,
                in: RoundedRectangle(cornerRadius: Theme.Radius.sm)
            )
            .animation(.easeOut(duration: 0.15), value: isFocused)
    }
}

extension TextFieldStyle where Self == HoundTextFieldStyle {
    static var houndField: HoundTextFieldStyle { .init() }
}
