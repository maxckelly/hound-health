import Foundation

/// The tabs shown inside the authenticated experience.
///
/// Each case should have a matching nav path property on `AppRouter`
/// and a tab entry in `MainTabView`.
enum AppTab: Hashable, CaseIterable {
    case home
}
