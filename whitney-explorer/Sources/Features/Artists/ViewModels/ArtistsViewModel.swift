import Foundation

@Observable
@MainActor
final class ArtistsViewModel {
    private let apiClient: APIClientProtocol
    private let debouncer = Debouncer()

    var items: [Artist] = []
    var filteredItems: [Artist] = []
    var searchText: String = "" {
        didSet { filterItems() }
    }
    var isLoading = false
    var error: Error?
    var hasMorePages = true
    private var backgroundLoadTask: Task<Void, Never>?

    var sections: [(letter: String, artists: [Artist])] {
        let grouped = Dictionary(grouping: filteredItems) { $0.firstLetter }
        return grouped.keys.sorted().map { letter in
            (letter: letter, artists: grouped[letter]!)
        }
    }

    var sectionIndex: [String] {
        sections.map(\.letter)
    }

    init(apiClient: APIClientProtocol = WhitneyAPIClient()) {
        self.apiClient = apiClient
    }

    func load() async {
        guard !isLoading else { return }
        backgroundLoadTask?.cancel()
        isLoading = true
        error = nil
        items = []
        hasMorePages = true
        do {
            let first = try await apiClient.fetchArtists(page: 1)
            items = first.items
            hasMorePages = first.hasNextPage
            filterItems()
        } catch {
            self.error = error
        }
        isLoading = false

        // Load remaining pages in a separate Task so SwiftUI
        // task cancellation from view re-renders won't stop it.
        if hasMorePages {
            backgroundLoadTask = Task { [apiClient] in
                var page = 2
                while self.hasMorePages {
                    do {
                        let response = try await apiClient.fetchArtists(page: page)
                        self.items.append(contentsOf: response.items)
                        self.hasMorePages = response.hasNextPage
                        self.filterItems()
                        page += 1
                    } catch {
                        break
                    }
                }
            }
        }
    }

    private func filterItems() {
        guard !searchText.isEmpty else {
            filteredItems = items
            return
        }
        let query = searchText.lowercased()
        filteredItems = items.filter { artist in
            artist.displayName.lowercased().contains(query)
        }
    }
}
