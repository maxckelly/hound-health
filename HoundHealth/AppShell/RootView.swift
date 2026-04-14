import SwiftUI

/// App root. Performs a hard swap between the auth wall and the
/// authenticated tab experience based on `AppState.isAuthenticated`.
///
/// This is intentionally a swap rather than a push: when the user
/// signs out, the entire tab + nav stack is torn down, so there's no
/// stale in-memory state left over from the previous session.
struct RootView: View {
    @Environment(AppState.self) private var appState
    @Environment(AppServices.self) private var services

    var body: some View {
        Group {
            if appState.isAuthenticated {
                MainTabView()
            } else {
                NavigationStack {
                    AuthWallScreen(viewModel: AuthWallViewModel())
                        .navigationDestination(for: AuthRoute.self) { $0.destination }
                }
            }
        }
        .task {
            await appState.restoreSession(client: services.supabase)
        }
    }
}

#Preview("Signed out") {
    RootView()
        .environment(AppState())
        .environment(AppRouter())
        .environment(AppServices.preview())
}

#Preview("Signed in") {
    let state: AppState = {
        let s = AppState()
        s.isAuthenticated = true
        return s
    }()
    RootView()
        .environment(state)
        .environment(AppRouter())
        .environment(AppServices.preview())
}
