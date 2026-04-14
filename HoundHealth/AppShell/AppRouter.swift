import Foundation
import Observation

/// Centralised navigation state for the authenticated experience.
///
/// Owns:
///   - the currently selected tab
///   - one typed nav path per tab (added as features are built)
///
/// Deliberately *not* a coordinator — it holds state, views observe it,
/// and view models mutate it via environment lookup. Cross-feature jumps
/// are just two lines:
///
///     router.switchTab(.dogs)
///     router.dogsPath.append(.profile(id: dogId))
///
/// ## Adding a new tab
///
/// 1. Define the feature's own route enum next to the feature, e.g.
///    `DogsRoute: Hashable` in `Features/Dogs/DogsRoute.swift`. Keep
///    route enums *per feature* so this file never grows a mega-enum.
/// 2. Add a `case` on `AppTab`.
/// 3. Add a `var dogsPath: [DogsRoute] = []` property below.
/// 4. Add the tab in `MainTabView`, wrapping the feature root in a
///    `NavigationStack(path: $router.dogsPath)` with a
///    `.navigationDestination(for: DogsRoute.self)` dispatch.
@Observable
@MainActor
final class AppRouter {
    var selectedTab: AppTab = .home

    // MARK: Per-tab navigation paths

    var homePath: [HomeRoute] = []

    // MARK: Global overlays

    var showPetSelect = false

    // MARK: Helpers

    func switchTab(_ tab: AppTab) {
        selectedTab = tab
    }
}
