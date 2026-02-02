import Foundation
import Testing
@testable import whitney_explorer

@MainActor
struct ArtworksViewModelTests {

    @Test func loadsDataSuccessfully() async {
        let mock = MockAPIClient()
        mock.artworksResult = .success(
            PaginatedResponse(items: [.sample], total: 1, hasNextPage: false)
        )
        let vm = ArtworksViewModel(apiClient: mock)

        await vm.load()

        #expect(vm.items.count == 1)
        #expect(vm.isLoading == false)
        #expect(vm.error == nil)
    }

    @Test func handlesLoadError() async {
        let mock = MockAPIClient()
        mock.artworksResult = .failure(APIError.networkError(URLError(.notConnectedToInternet)))
        let vm = ArtworksViewModel(apiClient: mock)

        await vm.load()

        #expect(vm.items.isEmpty)
        #expect(vm.error != nil)
        #expect(vm.isLoading == false)
    }

    @Test func filtersItemsByTitle() async {
        let mock = MockAPIClient()
        let artworks = [
            Artwork(id: 1, tmsId: 1, title: "Moon River", displayDate: nil, displayArtistText: nil, medium: nil, dimensions: nil, classification: nil, accessionNumber: nil, creditLine: nil, description: nil, onView: false, images: [], artistIds: []),
            Artwork(id: 2, tmsId: 2, title: "Sunrise", displayDate: nil, displayArtistText: nil, medium: nil, dimensions: nil, classification: nil, accessionNumber: nil, creditLine: nil, description: nil, onView: false, images: [], artistIds: [])
        ]
        mock.artworksResult = .success(
            PaginatedResponse(items: artworks, total: 2, hasNextPage: false)
        )
        let vm = ArtworksViewModel(apiClient: mock)

        await vm.load()
        vm.searchText = "moon"

        #expect(vm.filteredItems.count == 1)
        #expect(vm.filteredItems.first?.title == "Moon River")
    }

    @Test func filtersItemsByArtist() async {
        let mock = MockAPIClient()
        let artworks = [
            Artwork(id: 1, tmsId: 1, title: "Work A", displayDate: nil, displayArtistText: "Picasso", medium: nil, dimensions: nil, classification: nil, accessionNumber: nil, creditLine: nil, description: nil, onView: false, images: [], artistIds: []),
            Artwork(id: 2, tmsId: 2, title: "Work B", displayDate: nil, displayArtistText: "Monet", medium: nil, dimensions: nil, classification: nil, accessionNumber: nil, creditLine: nil, description: nil, onView: false, images: [], artistIds: [])
        ]
        mock.artworksResult = .success(
            PaginatedResponse(items: artworks, total: 2, hasNextPage: false)
        )
        let vm = ArtworksViewModel(apiClient: mock)

        await vm.load()
        vm.searchText = "picasso"

        #expect(vm.filteredItems.count == 1)
        #expect(vm.filteredItems.first?.displayArtistText == "Picasso")
    }

    @Test func emptySearchShowsAllItems() async {
        let mock = MockAPIClient()
        mock.artworksResult = .success(
            PaginatedResponse(items: [.sample], total: 1, hasNextPage: false)
        )
        let vm = ArtworksViewModel(apiClient: mock)

        await vm.load()
        vm.searchText = "xyz"
        #expect(vm.filteredItems.isEmpty)

        vm.searchText = ""
        #expect(vm.filteredItems.count == 1)
    }

    @Test func paginationLoadsMore() async {
        let mock = MockAPIClient()
        mock.artworksResult = .success(
            PaginatedResponse(items: [.sample], total: 2, hasNextPage: true)
        )
        let vm = ArtworksViewModel(apiClient: mock)

        await vm.load()
        #expect(vm.items.count == 1)
        #expect(vm.hasMorePages == true)

        let page2 = Artwork(id: 2, tmsId: 2, title: "Second", displayDate: nil, displayArtistText: nil, medium: nil, dimensions: nil, classification: nil, accessionNumber: nil, creditLine: nil, description: nil, onView: false, images: [], artistIds: [])
        mock.artworksResult = .success(
            PaginatedResponse(items: [page2], total: 2, hasNextPage: false)
        )

        await vm.loadMore()
        #expect(vm.items.count == 2)
        #expect(vm.hasMorePages == false)
    }
}
