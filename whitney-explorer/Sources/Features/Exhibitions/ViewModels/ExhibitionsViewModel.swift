import Foundation

enum ExhibitionSort: String, CaseIterable {
    case date = "Date"
    case alphabetical = "A–Z"
}

@Observable
@MainActor
final class ExhibitionsViewModel {
    private let apiClient: APIClientProtocol

    var items: [Exhibition] = []
    var sortedItems: [Exhibition] = []
    var sortOrder: ExhibitionSort = .date {
        didSet { sortItems() }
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
            let response = try await apiClient.fetchExhibitions(page: currentPage)
            items = response.items
            hasMorePages = response.hasNextPage
            sortItems()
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
            let response = try await apiClient.fetchExhibitions(page: currentPage)
            items.append(contentsOf: response.items)
            hasMorePages = response.hasNextPage
            sortItems()
        } catch {
            currentPage -= 1
        }
        isLoadingMore = false
    }

    private func sortItems() {
        switch sortOrder {
        case .date:
            sortedItems = items.sorted { a, b in
                (b.startTime ?? .distantPast) < (a.startTime ?? .distantPast)
            }
        case .alphabetical:
            sortedItems = items.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }
}
