import Foundation
import Observation
import Supabase

@Observable
@MainActor
final class AppState {
    var isAuthenticated: Bool = false
    private(set) var session: Session?

    func didSignIn(session: Session) {
        self.session = session
        isAuthenticated = true
    }

    func signOut(client: SupabaseClient) async {
        try? await AuthMutations.signOut(client: client)
        session = nil
        isAuthenticated = false
    }

    /// Restores auth state from an existing Supabase session on app launch.
    func restoreSession(client: SupabaseClient) async {
        if let existing = try? await AuthQueries.currentSession(client: client) {
            session = existing
            isAuthenticated = true
        }
    }
}
