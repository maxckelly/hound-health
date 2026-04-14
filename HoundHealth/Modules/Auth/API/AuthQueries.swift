import Foundation
import Supabase

struct AuthQueries {
    /// Returns the current session, or `nil` if the user is not signed in.
    static func currentSession(client: SupabaseClient) async throws -> Session? {
        try? await client.auth.session
    }

    /// Returns the currently signed-in user, or `nil`.
    static func currentUser(client: SupabaseClient) async throws -> User? {
        try await client.auth.session.user
    }
}
