import SwiftUI

struct EmailAuthScreen: View {
    @State var viewModel: EmailAuthViewModel
    @Environment(AppServices.self) private var services
    @State private var otpSent = false

    var body: some View {
        ZStack {
            Theme.Color.surface.ignoresSafeArea()
            VStack(spacing: 32) {
                VStack(spacing: 10) {
                    Text("Enter your email")
                        .font(Theme.Text.headline)
                        .foregroundStyle(Theme.Color.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text("Get started by entering your email. If you already have an account, use the same email to login")
                        .font(Theme.Text.caption)
                        .foregroundStyle(Theme.Color.onSurface)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                VStack(spacing: 10) {
                    TextField("Email", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .textFieldStyle(.houndField)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(Theme.Text.caption)
                        .foregroundStyle(.red)
                }

                Spacer()

                Button("Continue") {
                    Task {
                        await viewModel.submit(client: services.supabase)
                        if viewModel.errorMessage == nil {
                            otpSent = true
                        }
                    }
                }
                .buttonStyle(.primaryCTA)
                .disabled(!viewModel.isEmailValid || viewModel.isLoading)
            }.padding(.all, 32)
        }
        .navigationDestination(isPresented: $otpSent) {
            CodeVerificationScreen(
                viewModel: CodeVerificationViewModel(email: viewModel.email)
            )
        }
    }
}

#Preview {
    NavigationStack {
        EmailAuthScreen(viewModel: EmailAuthViewModel())
            .environment(AppState())
            .environment(AppServices.preview())
    }
}
