import Foundation

enum Endpoints {
    static let baseURL = "https://whitney.org/api"

    static func artworks(page: Int) -> URL? {
        URL(string: "\(baseURL)/artworks?page=\(page)")
    }

    static func artwork(id: Int) -> URL? {
        URL(string: "\(baseURL)/artworks/\(id)")
    }

    static func artists(page: Int) -> URL? {
        URL(string: "\(baseURL)/artists?page=\(page)")
    }

    static func artist(id: String) -> URL? {
        URL(string: "\(baseURL)/artists/\(id)")
    }

    static func artistArtworks(id: String) -> URL? {
        URL(string: "\(baseURL)/artists/\(id)/artworks")
    }

    static func artistExhibitions(id: String) -> URL? {
        URL(string: "\(baseURL)/artists/\(id)/exhibitions")
    }

    static func exhibitions(page: Int) -> URL? {
        URL(string: "\(baseURL)/exhibitions?page=\(page)")
    }

    static func exhibition(id: Int) -> URL? {
        URL(string: "\(baseURL)/exhibitions/\(id)")
    }
}
