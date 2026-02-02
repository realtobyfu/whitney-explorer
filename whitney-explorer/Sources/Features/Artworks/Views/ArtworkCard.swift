import SwiftUI

struct ArtworkCard: View {
    let artwork: Artwork

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            AsyncImageView(url: artwork.primaryImageURL)

            VStack(alignment: .leading, spacing: 4) {
                Text(artwork.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                if let artist = artwork.displayArtistText {
                    HStack(spacing: 0) {
                        Text(artist)
                        if let date = artwork.displayDate {
                            Text(", \(date)")
                        }
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(Color.whitneyMediumGray)
                    .lineLimit(1)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(.bottom, 24)
    }
}
