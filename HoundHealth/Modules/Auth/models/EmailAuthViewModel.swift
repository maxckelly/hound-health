import Foundation
import Observation
import Supabase

@Observable
@MainActor
final class EmailAuthViewModel {
    var email = ""
    var isLoading = false
    var errorMessage: String?

    var isEmailValid: Bool {
        email.contains("@") && email.contains(".")
    }

    func submit(client: SupabaseClient) async {
        guard isEmailValid else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            try await AuthMutations.sendOTP(email: email, client: client)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
