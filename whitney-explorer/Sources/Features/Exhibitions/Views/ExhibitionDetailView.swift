import SwiftUI

struct ExhibitionDetailView: View {
    let exhibition: Exhibition

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(exhibition.title)
                        .whitneyTitle()

                    if !exhibition.dateRangeText.isEmpty {
                        Text(exhibition.dateRangeText)
                            .whitneyCaption()
                    }
                }

                // Description
                if let text = exhibition.primaryText, !text.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About")
                            .whitneyDetailLabel()

                        Text(strippedHTML(text))
                            .whitneyBody()
                    }
                }
            }
            .padding(20)
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func strippedHTML(_ html: String) -> String {
        guard let data = html.data(using: .utf8),
              let attributed = try? NSAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
              ) else {
            return html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        }
        return attributed.string
    }
}
