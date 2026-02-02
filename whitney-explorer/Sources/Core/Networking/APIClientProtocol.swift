import Foundation

struct PaginatedResponse<T: Decodable & Sendable>: Sendable {
    let items: [T]
    let total: Int?
    let hasNextPage: Bool
}

protocol APIClientProtocol: Sendable {
    func fetchArtworks(page: Int) async throws -> PaginatedResponse<Artwork>
    func fetchArtwork(id: Int) async throws -> Artwork
    func fetchArtists(page: Int) async throws -> PaginatedResponse<Artist>
    func fetchArtist(id: String) async throws -> Artist
    func fetchArtistArtworks(id: String) async throws -> [Artwork]
    func fetchArtistExhibitions(id: String) async throws -> [Exhibition]
    func fetchExhibitions(page: Int) async throws -> PaginatedResponse<Exhibition>
    func fetchExhibition(id: Int) async throws -> Exhibition
}

// MARK: - JSON API Response Wrapper

struct JSONAPIResponse<T: Decodable>: Decodable {
    let data: [T]
    let meta: JSONAPIMeta?

    private enum CodingKeys: String, CodingKey {
        case data, meta
    }
}

struct JSONAPISingleResponse<T: Decodable>: Decodable {
    let data: T

    private enum CodingKeys: String, CodingKey {
        case data
    }
}

struct JSONAPIMeta: Decodable {
    let total: Int?
    let links: JSONAPILinks?

    private enum CodingKeys: String, CodingKey {
        case total, links
    }
}

struct JSONAPILinks: Decodable {
    let prev: String?
    let next: String?
    let first: String?
    let last: String?
}
