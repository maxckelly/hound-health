import SwiftUI

enum AuthRoute: Hashable {
    case emailAuth
    case codeVerification(email: String)

    @MainActor @ViewBuilder
    var destination: some View {
        switch self {
        case .emailAuth:
            EmailAuthScreen(viewModel: EmailAuthViewModel())
        case .codeVerification(let email):
            CodeVerificationScreen(viewModel: CodeVerificationViewModel(email: email))
        }
    }
}
