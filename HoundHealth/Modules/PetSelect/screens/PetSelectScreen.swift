import SwiftUI

struct PetSelectScreen: View {
    @State var viewModel: PetSelectViewModel
    
    var body: some View {
            VStack(spacing: 16) {
                Image(systemName: "pawprint.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.blue)

                Text("Luna")
                    .font(.title2.bold())
                    .foregroundStyle(Theme.Color.onSurfaceVariant)

                Text("Golden Retriever · 3 yrs")
                    .font(.subheadline)
                    .foregroundStyle(Theme.Color.onSurface)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(Theme.Color.surface))
            .navigationTitle("Pet Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

#Preview {
    NavigationStack {
        PetSelectScreen(viewModel: PetSelectViewModel())
    }
}
