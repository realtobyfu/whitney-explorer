import SwiftUI

struct ExhibitionCard: View {
    let exhibition: Exhibition

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(exhibition.title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(2)

            if !exhibition.dateRangeText.isEmpty {
                Text(exhibition.dateRangeText)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.whitneyMediumGray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .padding(.horizontal, 4)
        .opacity(exhibition.isPast ? 0.5 : 1.0)
    }
}
