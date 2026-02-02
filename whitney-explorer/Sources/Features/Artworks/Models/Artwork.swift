import Foundation

struct Artwork: Identifiable, Hashable, Sendable {
    let id: Int
    let tmsId: Int
    let title: String
    let displayDate: String?
    let displayArtistText: String?
    let medium: String?
    let dimensions: String?
    let classification: String?
    let accessionNumber: String?
    let creditLine: String?
    let description: String?
    let onView: Bool
    let images: [ArtworkImage]
    let artistIds: [String]

    var primaryImageURL: URL? {
        guard let urlString = images.first?.url else { return nil }
        return URL(string: urlString)
    }

    static let sample = Artwork(
        id: 1,
        tmsId: 1,
        title: "Sample Artwork",
        displayDate: "2024",
        displayArtistText: "Sample Artist",
        medium: "Oil on canvas",
        dimensions: "24 × 36 in.",
        classification: "Paintings",
        accessionNumber: "2024.1",
        creditLine: "Gift of the artist",
        description: nil,
        onView: true,
        images: [],
        artistIds: []
    )
}

struct ArtworkImage: Hashable, Sendable {
    let id: Int
    let url: String
}

// MARK: - JSON API Decoding

extension Artwork: Decodable {
    private enum TopKeys: String, CodingKey {
        case id, type, attributes, relationships
    }

    private enum AttributeKeys: String, CodingKey {
        case id, tmsId = "tms_id", title
        case displayDate = "display_date"
        case displayArtistText = "display_artist_text"
        case medium, dimensions, classification
        case accessionNumber = "accession_number"
        case creditLine = "credit_line"
        case description
        case onView = "on_view"
        case images
    }

    private enum RelationshipKeys: String, CodingKey {
        case artists
    }

    private enum RelationshipDataKeys: String, CodingKey {
        case data
    }

    private enum RelationshipItemKeys: String, CodingKey {
        case id, type
    }

    init(from decoder: Decoder) throws {
        let top = try decoder.container(keyedBy: TopKeys.self)
        let attrs = try top.nestedContainer(keyedBy: AttributeKeys.self, forKey: .attributes)

        self.id = try attrs.decode(Int.self, forKey: .id)
        self.tmsId = try attrs.decode(Int.self, forKey: .tmsId)
        self.title = try attrs.decode(String.self, forKey: .title)
        self.displayDate = try attrs.decodeIfPresent(String.self, forKey: .displayDate)
        self.displayArtistText = try attrs.decodeIfPresent(String.self, forKey: .displayArtistText)
        self.medium = try attrs.decodeIfPresent(String.self, forKey: .medium)
        self.dimensions = try attrs.decodeIfPresent(String.self, forKey: .dimensions)
        self.classification = try attrs.decodeIfPresent(String.self, forKey: .classification)
        self.accessionNumber = try attrs.decodeIfPresent(String.self, forKey: .accessionNumber)
        self.creditLine = try attrs.decodeIfPresent(String.self, forKey: .creditLine)
        self.description = try attrs.decodeIfPresent(String.self, forKey: .description)
        self.onView = (try? attrs.decode(Bool.self, forKey: .onView)) ?? false
        self.images = (try? attrs.decode([ArtworkImage].self, forKey: .images)) ?? []

        // Decode artist relationship IDs
        var artistIdList: [String] = []
        if top.contains(.relationships) {
            let relationships = try top.nestedContainer(keyedBy: RelationshipKeys.self, forKey: .relationships)
            if relationships.contains(.artists) {
                let artistsRel = try relationships.nestedContainer(keyedBy: RelationshipDataKeys.self, forKey: .artists)
                if let items = try? artistsRel.decode([RelationshipArtist].self, forKey: .data) {
                    artistIdList = items.map(\.id)
                }
            }
        }
        self.artistIds = artistIdList
    }
}

private struct RelationshipArtist: Decodable {
    let id: String
    let type: String
}

extension ArtworkImage: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id, url
    }
}
