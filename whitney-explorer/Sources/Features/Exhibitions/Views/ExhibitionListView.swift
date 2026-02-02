import SwiftUI

struct ExhibitionListView: View {
    let exhibitions: [Exhibition]
    let hasMore: Bool
    let onLoadMore: () async -> Void

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(exhibitions) { exhibition in
                NavigationLink(value: exhibition) {
                    ExhibitionCard(exhibition: exhibition)
                }
                .buttonStyle(.plain)
            }

            if hasMore && !exhibitions.isEmpty {
                ProgressView()
                    .tint(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .task {
                        await onLoadMore()
                    }
            }
        }
        .padding(.horizontal, 16)
    }
}
