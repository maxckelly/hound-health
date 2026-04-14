import SwiftUI

struct CodeVerificationScreen: View {
    @State var viewModel: CodeVerificationViewModel
    @Environment(AppServices.self) private var services
    @Environment(AppState.self) private var appState

    var body: some View {
        ZStack {
            Theme.Color.surface.ignoresSafeArea()
            VStack(spacing: 32) {
                VStack(spacing: 10) {
                    Text("Verify your code")
                        .font(Theme.Text.headline)
                        .foregroundStyle(Theme.Color.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text("We sent a 6-digit code to \(viewModel.email)")
                        .font(Theme.Text.caption)
                        .foregroundStyle(Theme.Color.onSurface)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                TextField("Code", text: $viewModel.code)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.houndField)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(Theme.Text.caption)
                        .foregroundStyle(.red)
                }

                Spacer()

                Button("Verify") {
                    Task {
                        await viewModel.submit(client: services.supabase, appState: appState)
                    }
                }
                .buttonStyle(.primaryCTA)
                .disabled(viewModel.code.isEmpty || viewModel.isLoading)
            }.padding(.all, 32)
        }
    }
}

#Preview {
    CodeVerificationScreen(viewModel: CodeVerificationViewModel(email: "test@example.com"))
        .environment(AppState())
        .environment(AppServices.preview())
}
