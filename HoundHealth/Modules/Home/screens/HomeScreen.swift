import SwiftUI

struct HomeScreen: View {
    @State var viewModel: HomeViewModel
    var petSelectNamespace: Namespace.ID

    var body: some View {
        ZStack {
            Theme.Color.surface.ignoresSafeArea()
        }.tabNavBar(petSelectNamespace: petSelectNamespace).navigationTitle("Home").toolbarBackground(Theme.Color.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar) 
    }
}

private struct HomeScreenPreview: View {
    @Namespace private var ns
    var body: some View {
        NavigationStack {
            HomeScreen(viewModel: HomeViewModel(), petSelectNamespace: ns)
        }
        .environment(AppState())
        .environment(AppServices.preview())
        .environment(AppRouter())
    }
}

#Preview {
    HomeScreenPreview()
}
