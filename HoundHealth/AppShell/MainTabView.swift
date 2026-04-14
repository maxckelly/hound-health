import SwiftUI

/// Host for the authenticated tab experience.
///
/// Each tab wraps its feature root in a `NavigationStack` bound to the
/// matching per-tab path on `AppRouter`.
struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Namespace private var petSelectTransition

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.selectedTab) {
            NavigationStack(path: $router.homePath) {
                HomeScreen(viewModel: HomeViewModel(), petSelectNamespace: petSelectTransition)
                    .navigationDestination(for: HomeRoute.self) { route in
                        // Add destinations as HomeRoute cases are defined
                    }
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(AppTab.home)
        }
        .fullScreenCover(isPresented: $router.showPetSelect) {
            NavigationStack {
                PetSelectRoute.petDetail.destination
            }
            .navigationTransition(.zoom(sourceID: "petAvatar", in: petSelectTransition))
        }
    }
}
