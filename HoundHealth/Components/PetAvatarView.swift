import SwiftUI

struct PetAvatarView: View {
    let imageURL: URL?
    let ringColor: Color
    var size: CGFloat = 60

    var body: some View {
        avatarContent
            .frame(width: size, height: size).clipShape(Circle())
    }

    @ViewBuilder
    private var avatarContent: some View {
        if let url = imageURL {
            AsyncImage(url: url) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else if phase.error != nil {
                    placeholder
                } else {
                    ProgressView()
                        .frame(width: size, height: size)
                }
            }
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        Color(uiColor: .secondarySystemBackground).overlay {
            Text("🐕")
                .font(.system(size: size * 0.45))
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        PetAvatarView(imageURL: URL(string: "https://placecats.com/60/60"), ringColor: .green)
        PetAvatarView(imageURL: URL(string: "https://placecats.com/61/61"), ringColor: .orange)
        PetAvatarView(imageURL: nil, ringColor: .purple)
    }
    .padding()
}
