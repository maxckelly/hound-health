import Foundation
import Supabase

enum AuthError: Error, LocalizedError {
    case missingSession

    var errorDescription: String? {
        switch self {
        case .missingSession:
            "Verification succeeded but no session was returned."
        }
    }
}

struct AuthMutations {
    /// Sends a one-time password to the given email address.
    static func sendOTP(email: String, client: SupabaseClient) async throws {
        try await client.auth.signInWithOTP(email: email, shouldCreateUser: true)
    }

    /// Verifies the OTP code the user received via email.
    static func verifyOTP(
        email: String,
        code: String,
        client: SupabaseClient
    ) async throws -> Session {
        let response = try await client.auth.verifyOTP(email: email, token: code, type: .email)
        guard let session = response.session else { throw AuthError.missingSession }
        return session
    }

    /// Signs out the current user.
    static func signOut(client: SupabaseClient) async throws {
        try await client.auth.signOut()
    }
}
