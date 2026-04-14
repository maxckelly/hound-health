import SwiftUI

struct TabNavBarModifier: ViewModifier {
    let action: () -> Void
    let petSelectNamespace: Namespace.ID
    @Environment(AppRouter.self) private var router

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button {
                        router.showPetSelect = true
                    } label: {
                        PetAvatarView(imageURL: URL(string: "https://placecats.com/60/60"), ringColor: Color.red)
                            .clipShape(Circle())
                            .matchedTransitionSource(id: "petAvatar", in: petSelectNamespace)
                    }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button("Settings", systemImage: "bell.fill") {

                    }
                }
            }
    }
}

extension View {
    func tabNavBar(petSelectNamespace: Namespace.ID, action: @escaping () -> Void = {}) -> some View {
        modifier(TabNavBarModifier(action: action, petSelectNamespace: petSelectNamespace))
    }
}
