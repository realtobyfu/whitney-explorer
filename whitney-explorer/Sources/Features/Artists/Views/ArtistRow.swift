import SwiftUI

struct ArtistRow: View {
    let artist: Artist

    var body: some View {
        HStack {
            Text(artist.displayName)
                .font(.system(size: 16))
                .foregroundStyle(.primary)

            Spacer()

            if let date = artist.displayDate {
                Text(date)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.whitneyMediumGray)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
    }
}
