import Foundation
import Testing
@testable import whitney_explorer

@MainActor
struct ArtistsViewModelTests {

    @Test func loadsDataSuccessfully() async {
        let mock = MockAPIClient()
        mock.artistsResult = .success(
            PaginatedResponse(items: [.sample], total: 1, hasNextPage: false)
        )
        let vm = ArtistsViewModel(apiClient: mock)

        await vm.load()

        #expect(vm.items.count == 1)
        #expect(vm.isLoading == false)
        #expect(vm.error == nil)
    }

    @Test func handlesLoadError() async {
        let mock = MockAPIClient()
        mock.artistsResult = .failure(APIError.networkError(URLError(.notConnectedToInternet)))
        let vm = ArtistsViewModel(apiClient: mock)

        await vm.load()

        #expect(vm.items.isEmpty)
        #expect(vm.error != nil)
    }

    @Test func filtersArtistsByName() async {
        let mock = MockAPIClient()
        let artists = [
            Artist(id: 1, tmsId: 1, displayName: "Andy Warhol", sortName: "Warhol Andy", displayDate: "1928–1987", beginDate: "1928", endDate: "1987", biography: nil, onView: false, collection: true, artworksLink: nil, exhibitionsLink: nil),
            Artist(id: 2, tmsId: 2, displayName: "Georgia O'Keeffe", sortName: "O'Keeffe Georgia", displayDate: "1887–1986", beginDate: "1887", endDate: "1986", biography: nil, onView: false, collection: true, artworksLink: nil, exhibitionsLink: nil)
        ]
        mock.artistsResult = .success(
            PaginatedResponse(items: artists, total: 2, hasNextPage: false)
        )
        let vm = ArtistsViewModel(apiClient: mock)

        await vm.load()
        vm.searchText = "warhol"

        #expect(vm.filteredItems.count == 1)
        #expect(vm.filteredItems.first?.displayName == "Andy Warhol")
    }

    @Test func groupsArtistsAlphabetically() async {
        let mock = MockAPIClient()
        let artists = [
            Artist(id: 1, tmsId: 1, displayName: "Andy Warhol", sortName: "Warhol Andy", displayDate: nil, beginDate: nil, endDate: nil, biography: nil, onView: false, collection: true, artworksLink: nil, exhibitionsLink: nil),
            Artist(id: 2, tmsId: 2, displayName: "Georgia O'Keeffe", sortName: "O'Keeffe Georgia", displayDate: nil, beginDate: nil, endDate: nil, biography: nil, onView: false, collection: true, artworksLink: nil, exhibitionsLink: nil),
            Artist(id: 3, tmsId: 3, displayName: "Willem de Kooning", sortName: "de Kooning Willem", displayDate: nil, beginDate: nil, endDate: nil, biography: nil, onView: false, collection: true, artworksLink: nil, exhibitionsLink: nil)
        ]
        mock.artistsResult = .success(
            PaginatedResponse(items: artists, total: 3, hasNextPage: false)
        )
        let vm = ArtistsViewModel(apiClient: mock)

        await vm.load()

        let letters = vm.sections.map(\.letter)
        #expect(letters.contains("W"))
        #expect(letters.contains("O"))
        #expect(letters.contains("D"))
    }
}
