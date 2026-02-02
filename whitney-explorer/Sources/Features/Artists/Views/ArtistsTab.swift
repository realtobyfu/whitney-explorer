import SwiftUI

struct ArtistsTab: View {
    @State private var viewModel = ArtistsViewModel()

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
                    EmptyStateView(message: "No artists found")
                } else {
                    VStack(spacing: 0) {
                        SearchBar(
                            text: $viewModel.searchText,
                            placeholder: "Search artists..."
                        )
                        .padding(.vertical, 8)

                        if viewModel.filteredItems.isEmpty && !viewModel.searchText.isEmpty {
                            EmptyStateView(message: "No results for \"\(viewModel.searchText)\"")
                        } else {
                            ArtistListView(
                                sections: viewModel.sections,
                                sectionIndex: viewModel.sectionIndex,
                                isLoadingMore: viewModel.hasMorePages
                            )
                        }
                    }
                }
            }
            .navigationTitle("Artists")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: Artist.self) { artist in
                ArtistDetailView(artistId: String(artist.id))
            }
            .navigationDestination(for: Artwork.self) { artwork in
                ArtworkDetailView(artwork: artwork)
            }
            .navigationDestination(for: Exhibition.self) { exhibition in
                ExhibitionDetailView(exhibition: exhibition)
            }
            .task {
                if viewModel.items.isEmpty {
                    await viewModel.load()
                }
            }
            .refreshable {
                await viewModel.load()
            }
        }
    }
}
