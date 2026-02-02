import SwiftUI

struct ImageItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ArtworkDetailView: View {
    let artwork: Artwork
    @State private var selectedImage: ImageItem?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero image - tappable for fullscreen
                AsyncImageView(url: artwork.primaryImageURL)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if let url = artwork.primaryImageURL {
                            withAnimation(.easeOut(duration: 0.2)) {
                                selectedImage = ImageItem(url: url)
                            }
                        }
                    }

                VStack(alignment: .leading, spacing: 24) {
                    // Title & Artist
                    VStack(alignment: .leading, spacing: 8) {
                        Text(artwork.title)
                            .whitneyTitle()

                        if let artist = artwork.displayArtistText {
                            if let artistId = artwork.artistIds.first {
                                NavigationLink(value: ArtistNavigation(id: artistId)) {
                                    Text(artist)
                                        .font(.system(size: 17))
                                        .foregroundStyle(Color.whitneyRed)
                                }
                            } else {
                                Text(artist)
                                    .font(.system(size: 17))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if let date = artwork.displayDate {
                            Text(date)
                                .whitneyCaption()
                        }
                    }

                    // Details
                    VStack(alignment: .leading, spacing: 16) {
                        detailRow(label: "Medium", value: artwork.medium)
                        detailRow(label: "Dimensions", value: artwork.dimensions)
                        detailRow(label: "Classification", value: artwork.classification)
                        detailRow(label: "Credit Line", value: artwork.creditLine)
                        detailRow(label: "Accession Number", value: artwork.accessionNumber)
                    }
                }
                .padding(20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if let item = selectedImage {
                FullScreenImageView(url: item.url) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        selectedImage = nil
                    }
                }
                .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private func detailRow(label: String, value: String?) -> some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .whitneyDetailLabel()
                Text(value)
                    .whitneyBody()
            }
        }
    }
}

struct ArtistNavigation: Hashable {
    let id: String
}
