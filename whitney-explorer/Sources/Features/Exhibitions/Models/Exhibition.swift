import Foundation

struct Exhibition: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let startTime: Date?
    let endTime: Date?
    let dateOverride: String?
    let primaryText: String?
    let primaryMediaId: Int?
    let url: String?

    var isPast: Bool {
        guard let end = endTime else { return false }
        return end < Date()
    }

    var dateRangeText: String {
        if let override = dateOverride, !override.isEmpty {
            return override
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        let start = startTime.map { formatter.string(from: $0) } ?? ""
        let end = endTime.map { formatter.string(from: $0) } ?? ""
        if start.isEmpty && end.isEmpty { return "" }
        if start.isEmpty { return end }
        if end.isEmpty { return start }
        return "\(start) – \(end)"
    }

    static let sample = Exhibition(
        id: 1,
        title: "Sample Exhibition",
        startTime: Date(),
        endTime: Date().addingTimeInterval(86400 * 30),
        dateOverride: nil,
        primaryText: "A sample exhibition description.",
        primaryMediaId: nil,
        url: nil
    )
}

// MARK: - JSON API Decoding

extension Exhibition: Decodable {
    private enum TopKeys: String, CodingKey {
        case id, type, attributes
    }

    private enum AttributeKeys: String, CodingKey {
        case id, title
        case startTime = "start_time"
        case endTime = "end_time"
        case dateOverride = "date_override"
        case primaryText = "primary_text"
        case primaryMediaId = "primary_media_id"
        case url
    }

    init(from decoder: Decoder) throws {
        let top = try decoder.container(keyedBy: TopKeys.self)
        let attrs = try top.nestedContainer(keyedBy: AttributeKeys.self, forKey: .attributes)

        self.id = try attrs.decode(Int.self, forKey: .id)
        self.title = try attrs.decode(String.self, forKey: .title)
        self.dateOverride = try attrs.decodeIfPresent(String.self, forKey: .dateOverride)
        self.primaryText = try attrs.decodeIfPresent(String.self, forKey: .primaryText)
        self.primaryMediaId = try attrs.decodeIfPresent(Int.self, forKey: .primaryMediaId)
        self.url = try attrs.decodeIfPresent(String.self, forKey: .url)

        let iso8601 = ISO8601DateFormatter()
        iso8601.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        if let startStr = try attrs.decodeIfPresent(String.self, forKey: .startTime) {
            self.startTime = iso8601.date(from: startStr)
        } else {
            self.startTime = nil
        }

        if let endStr = try attrs.decodeIfPresent(String.self, forKey: .endTime) {
            self.endTime = iso8601.date(from: endStr)
        } else {
            self.endTime = nil
        }
    }
}
