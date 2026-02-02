import Foundation
import Testing
@testable import whitney_explorer

@MainActor
struct ExhibitionsViewModelTests {

    @Test func loadsDataSuccessfully() async {
        let mock = MockAPIClient()
        mock.exhibitionsResult = .success(
            PaginatedResponse(items: [.sample], total: 1, hasNextPage: false)
        )
        let vm = ExhibitionsViewModel(apiClient: mock)

        await vm.load()

        #expect(vm.items.count == 1)
        #expect(vm.isLoading == false)
        #expect(vm.error == nil)
    }

    @Test func handlesLoadError() async {
        let mock = MockAPIClient()
        mock.exhibitionsResult = .failure(APIError.networkError(URLError(.notConnectedToInternet)))
        let vm = ExhibitionsViewModel(apiClient: mock)

        await vm.load()

        #expect(vm.items.isEmpty)
        #expect(vm.error != nil)
    }

    @Test func sortsByDateDescending() async {
        let mock = MockAPIClient()
        let exhibitions = [
            Exhibition(id: 1, title: "Old Show", startTime: Date(timeIntervalSince1970: 1000000), endTime: Date(timeIntervalSince1970: 2000000), dateOverride: nil, primaryText: nil, primaryMediaId: nil, url: nil),
            Exhibition(id: 2, title: "New Show", startTime: Date(timeIntervalSince1970: 3000000), endTime: Date(timeIntervalSince1970: 4000000), dateOverride: nil, primaryText: nil, primaryMediaId: nil, url: nil)
        ]
        mock.exhibitionsResult = .success(
            PaginatedResponse(items: exhibitions, total: 2, hasNextPage: false)
        )
        let vm = ExhibitionsViewModel(apiClient: mock)

        await vm.load()
        vm.sortOrder = .date

        #expect(vm.sortedItems.first?.title == "New Show")
        #expect(vm.sortedItems.last?.title == "Old Show")
    }

    @Test func sortsByAlphabetical() async {
        let mock = MockAPIClient()
        let exhibitions = [
            Exhibition(id: 1, title: "Zebra Exhibition", startTime: nil, endTime: nil, dateOverride: nil, primaryText: nil, primaryMediaId: nil, url: nil),
            Exhibition(id: 2, title: "Alpha Exhibition", startTime: nil, endTime: nil, dateOverride: nil, primaryText: nil, primaryMediaId: nil, url: nil)
        ]
        mock.exhibitionsResult = .success(
            PaginatedResponse(items: exhibitions, total: 2, hasNextPage: false)
        )
        let vm = ExhibitionsViewModel(apiClient: mock)

        await vm.load()
        vm.sortOrder = .alphabetical

        #expect(vm.sortedItems.first?.title == "Alpha Exhibition")
        #expect(vm.sortedItems.last?.title == "Zebra Exhibition")
    }

    @Test func detectsPastExhibitions() {
        let past = Exhibition(
            id: 1,
            title: "Past Show",
            startTime: Date(timeIntervalSince1970: 0),
            endTime: Date(timeIntervalSince1970: 86400),
            dateOverride: nil,
            primaryText: nil,
            primaryMediaId: nil,
            url: nil
        )
        let current = Exhibition(
            id: 2,
            title: "Current Show",
            startTime: Date(),
            endTime: Date().addingTimeInterval(86400 * 30),
            dateOverride: nil,
            primaryText: nil,
            primaryMediaId: nil,
            url: nil
        )

        #expect(past.isPast == true)
        #expect(current.isPast == false)
    }

    @Test func dateOverrideUsedWhenPresent() {
        let exhibition = Exhibition(
            id: 1,
            title: "Test",
            startTime: Date(),
            endTime: Date(),
            dateOverride: "Ongoing",
            primaryText: nil,
            primaryMediaId: nil,
            url: nil
        )

        #expect(exhibition.dateRangeText == "Ongoing")
    }
}
