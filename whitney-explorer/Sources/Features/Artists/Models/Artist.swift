import Foundation

struct Artist: Identifiable, Hashable, Sendable {
    let id: Int
    let tmsId: Int
    let displayName: String
    let sortName: String?
    let displayDate: String?
    let beginDate: String?
    let endDate: String?
    let biography: String?
    let onView: Bool
    let collection: Bool
    let artworksLink: String?
    let exhibitionsLink: String?

    var firstLetter: String {
        let name = sortName ?? displayName
        guard let first = name.first else { return "#" }
        let letter = String(first).uppercased()
        return letter.rangeOfCharacter(from: .letters) != nil ? letter : "#"
    }

    static let sample = Artist(
        id: 1,
        tmsId: 1,
        displayName: "Sample Artist",
        sortName: "Artist Sample",
        displayDate: "1900–2000",
        beginDate: "1900",
        endDate: "2000",
        biography: "A sample biography.",
        onView: false,
        collection: true,
        artworksLink: nil,
        exhibitionsLink: nil
    )
}

// MARK: - JSON API Decoding

extension Artist: Decodable {
    private enum TopKeys: String, CodingKey {
        case id, type, attributes
    }

    private enum AttributeKeys: String, CodingKey {
        case id
        case tmsId = "tms_id"
        case displayName = "display_name"
        case sortName = "sort_name"
        case displayDate = "display_date"
        case beginDate = "begin_date"
        case endDate = "end_date"
        case biography
        case onView = "on_view"
        case collection
        case links
    }

    private enum LinkKeys: String, CodingKey {
        case artworks, exhibitions
    }

    init(from decoder: Decoder) throws {
        let top = try decoder.container(keyedBy: TopKeys.self)
        let attrs = try top.nestedContainer(keyedBy: AttributeKeys.self, forKey: .attributes)

        self.id = try attrs.decode(Int.self, forKey: .id)
        self.tmsId = try attrs.decode(Int.self, forKey: .tmsId)
        self.displayName = try attrs.decode(String.self, forKey: .displayName)
        self.sortName = try attrs.decodeIfPresent(String.self, forKey: .sortName)
        self.displayDate = try attrs.decodeIfPresent(String.self, forKey: .displayDate)
        self.beginDate = try attrs.decodeIfPresent(String.self, forKey: .beginDate)
        self.endDate = try attrs.decodeIfPresent(String.self, forKey: .endDate)
        self.biography = try attrs.decodeIfPresent(String.self, forKey: .biography)
        self.onView = (try? attrs.decode(Bool.self, forKey: .onView)) ?? false
        self.collection = (try? attrs.decode(Bool.self, forKey: .collection)) ?? false

        if attrs.contains(.links) {
            let links = try attrs.nestedContainer(keyedBy: LinkKeys.self, forKey: .links)
            self.artworksLink = try links.decodeIfPresent(String.self, forKey: .artworks)
            self.exhibitionsLink = try links.decodeIfPresent(String.self, forKey: .exhibitions)
        } else {
            self.artworksLink = nil
            self.exhibitionsLink = nil
        }
    }
}
