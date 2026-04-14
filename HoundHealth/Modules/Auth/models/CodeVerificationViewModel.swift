import Foundation
import Observation
import Supabase

@Observable
@MainActor
final class CodeVerificationViewModel {
    let email: String
    var code = ""
    var isLoading = false
    var errorMessage: String?

    init(email: String) {
        self.email = email
    }

    func submit(client: SupabaseClient, appState: AppState) async {
        guard !code.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await AuthMutations.verifyOTP(
                email: email,
                code: code,
                client: client
            )
            appState.didSignIn(session: session)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
