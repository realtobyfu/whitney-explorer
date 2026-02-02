import Foundation

struct WhitneyAPIClient: APIClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    // MARK: - Artworks

    func fetchArtworks(page: Int) async throws -> PaginatedResponse<Artwork> {
        guard let url = Endpoints.artworks(page: page) else {
            throw APIError.invalidURL
        }
        return try await fetchPaginated(url: url)
    }

    func fetchArtwork(id: Int) async throws -> Artwork {
        guard let url = Endpoints.artwork(id: id) else {
            throw APIError.invalidURL
        }
        return try await fetchSingle(url: url)
    }

    // MARK: - Artists

    func fetchArtists(page: Int) async throws -> PaginatedResponse<Artist> {
        guard let url = Endpoints.artists(page: page) else {
            throw APIError.invalidURL
        }
        return try await fetchPaginated(url: url)
    }

    func fetchArtist(id: String) async throws -> Artist {
        guard let url = Endpoints.artist(id: id) else {
            throw APIError.invalidURL
        }
        return try await fetchSingle(url: url)
    }

    func fetchArtistArtworks(id: String) async throws -> [Artwork] {
        guard let url = Endpoints.artistArtworks(id: id) else {
            throw APIError.invalidURL
        }
        let response: JSONAPIResponse<Artwork> = try await fetch(url: url)
        return response.data
    }

    func fetchArtistExhibitions(id: String) async throws -> [Exhibition] {
        guard let url = Endpoints.artistExhibitions(id: id) else {
            throw APIError.invalidURL
        }
        let response: JSONAPIResponse<Exhibition> = try await fetch(url: url)
        return response.data
    }

    // MARK: - Exhibitions

    func fetchExhibitions(page: Int) async throws -> PaginatedResponse<Exhibition> {
        guard let url = Endpoints.exhibitions(page: page) else {
            throw APIError.invalidURL
        }
        return try await fetchPaginated(url: url)
    }

    func fetchExhibition(id: Int) async throws -> Exhibition {
        guard let url = Endpoints.exhibition(id: id) else {
            throw APIError.invalidURL
        }
        return try await fetchSingle(url: url)
    }

    // MARK: - Private Helpers

    private func fetch<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await performRequest(url: url)
        return try decodeResponse(data: data, response: response)
    }

    private func fetchPaginated<T: Decodable & Sendable>(url: URL) async throws -> PaginatedResponse<T> {
        let response: JSONAPIResponse<T> = try await fetch(url: url)
        let hasNext = response.meta?.links?.next != nil
        return PaginatedResponse(
            items: response.data,
            total: response.meta?.total,
            hasNextPage: hasNext
        )
    }

    private func fetchSingle<T: Decodable>(url: URL) async throws -> T {
        let response: JSONAPISingleResponse<T> = try await fetch(url: url)
        return response.data
    }

    private func performRequest(url: URL) async throws(APIError) -> (Data, URLResponse) {
        do {
            return try await session.data(from: url)
        } catch {
            throw .networkError(error)
        }
    }

    private func decodeResponse<T: Decodable>(data: Data, response: URLResponse) throws(APIError) -> T {
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw .serverError(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw .decodingError(error)
        }
    }
}
