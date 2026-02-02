import Foundation

@Observable
@MainActor
final class ArtworksViewModel {
    private let apiClient: APIClientProtocol
    private let debouncer = Debouncer()

    var items: [Artwork] = []
    var filteredItems: [Artwork] = []
    var searchText: String = "" {
        didSet { filterItems() }
    }
    var isLoading = false
    var error: Error?
    var hasMorePages = true
    private var currentPage = 1
    private var isLoadingMore = false

    init(apiClient: APIClientProtocol = WhitneyAPIClient()) {
        self.apiClient = apiClient
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        currentPage = 1
        do {
            let response = try await apiClient.fetchArtworks(page: currentPage)
            items = response.items
            hasMorePages = response.hasNextPage
            filterItems()
        } catch {
            self.error = error
        }
        isLoading = false
    }

    func loadMore() async {
        guard hasMorePages, !isLoading, !isLoadingMore else { return }
        isLoadingMore = true
        currentPage += 1
        do {
            let response = try await apiClient.fetchArtworks(page: currentPage)
            items.append(contentsOf: response.items)
            hasMorePages = response.hasNextPage
            filterItems()
        } catch {
            currentPage -= 1
        }
        isLoadingMore = false
    }

    private func filterItems() {
        guard !searchText.isEmpty else {
            filteredItems = items
            return
        }
        let query = searchText.lowercased()
        filteredItems = items.filter { artwork in
            artwork.title.lowercased().contains(query)
            || (artwork.displayArtistText?.lowercased().contains(query) ?? false)
            || (artwork.classification?.lowercased().contains(query) ?? false)
        }
    }
}
