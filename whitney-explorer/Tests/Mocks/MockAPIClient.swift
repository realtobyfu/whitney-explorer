import Foundation
@testable import whitney_explorer

final class MockAPIClient: APIClientProtocol, @unchecked Sendable {
    var artworksResult: Result<PaginatedResponse<Artwork>, Error> = .success(
        PaginatedResponse(items: [], total: 0, hasNextPage: false)
    )
    var artworkResult: Result<Artwork, Error> = .success(.sample)
    var artistsResult: Result<PaginatedResponse<Artist>, Error> = .success(
        PaginatedResponse(items: [], total: 0, hasNextPage: false)
    )
    var artistResult: Result<Artist, Error> = .success(.sample)
    var artistArtworksResult: Result<[Artwork], Error> = .success([])
    var artistExhibitionsResult: Result<[Exhibition], Error> = .success([])
    var exhibitionsResult: Result<PaginatedResponse<Exhibition>, Error> = .success(
        PaginatedResponse(items: [], total: 0, hasNextPage: false)
    )
    var exhibitionResult: Result<Exhibition, Error> = .success(.sample)

    func fetchArtworks(page: Int) async throws -> PaginatedResponse<Artwork> {
        try artworksResult.get()
    }

    func fetchArtwork(id: Int) async throws -> Artwork {
        try artworkResult.get()
    }

    func fetchArtists(page: Int) async throws -> PaginatedResponse<Artist> {
        try artistsResult.get()
    }

    func fetchArtist(id: String) async throws -> Artist {
        try artistResult.get()
    }

    func fetchArtistArtworks(id: String) async throws -> [Artwork] {
        try artistArtworksResult.get()
    }

    func fetchArtistExhibitions(id: String) async throws -> [Exhibition] {
        try artistExhibitionsResult.get()
    }

    func fetchExhibitions(page: Int) async throws -> PaginatedResponse<Exhibition> {
        try exhibitionsResult.get()
    }

    func fetchExhibition(id: Int) async throws -> Exhibition {
        try exhibitionResult.get()
    }
}
