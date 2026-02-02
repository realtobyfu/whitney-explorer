import SwiftUI

struct ArtworkListView: View {
    let artworks: [Artwork]
    let isLoading: Bool
    let hasMore: Bool
    let onLoadMore: () async -> Void

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(artworks) { artwork in
                NavigationLink(value: artwork) {
                    ArtworkCard(artwork: artwork)
                }
                .buttonStyle(.plain)
            }

            if hasMore && !artworks.isEmpty {
                ProgressView()
                    .tint(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .task {
                        await onLoadMore()
                    }
            }
        }
        .padding(.horizontal, 16)
    }
}
