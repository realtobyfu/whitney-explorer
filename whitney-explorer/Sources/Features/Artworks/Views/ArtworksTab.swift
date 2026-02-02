import SwiftUI

struct ArtworksTab: View {
    @State private var viewModel = ArtworksViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.items.isEmpty {
                    LoadingView()
                } else if let error = viewModel.error, viewModel.items.isEmpty {
                    ErrorView(message: error.localizedDescription) {
                        Task { await viewModel.load() }
                    }
                } else if viewModel.items.isEmpty {
                    EmptyStateView(message: "No artworks found")
                } else {
                    scrollContent
                }
            }
            .navigationTitle("Artworks")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: Artwork.self) { artwork in
                ArtworkDetailView(artwork: artwork)
            }
            .navigationDestination(for: ArtistNavigation.self) { nav in
                ArtistDetailView(artistId: nav.id)
            }
            .task {
                if viewModel.items.isEmpty {
                    await viewModel.load()
                }
            }
        }
    }

    private var scrollContent: some View {
        VStack(spacing: 0) {
            SearchBar(
                text: $viewModel.searchText,
                placeholder: "Search artworks..."
            )
            .padding(.top, 4)
            .padding(.bottom, 8)

            if viewModel.filteredItems.isEmpty && !viewModel.searchText.isEmpty {
                EmptyStateView(message: "No results for \"\(viewModel.searchText)\"")
            } else {
                ScrollView {
                    ArtworkListView(
                        artworks: viewModel.filteredItems,
                        isLoading: viewModel.isLoading,
                        hasMore: viewModel.hasMorePages && viewModel.searchText.isEmpty,
                        onLoadMore: { await viewModel.loadMore() }
                    )
                }
                .refreshable {
                    await viewModel.load()
                }
            }
        }
    }
}
