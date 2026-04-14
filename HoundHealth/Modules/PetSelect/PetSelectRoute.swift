import SwiftUI

enum PetSelectRoute: Hashable {
    case petDetail
    
    @MainActor @ViewBuilder
    var destination: some View {
        switch self {
        case .petDetail:
            PetSelectScreen(viewModel: PetSelectViewModel())
        }
    }
}

