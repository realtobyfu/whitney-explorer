import SwiftUI

struct ArtistListView: View {
    let sections: [(letter: String, artists: [Artist])]
    let sectionIndex: [String]
    var isLoadingMore: Bool = false

    var body: some View {
        ScrollViewReader { proxy in
            List {
                ForEach(sections, id: \.letter) { section in
                    Section {
                        ForEach(section.artists) { artist in
                            NavigationLink(value: artist) {
                                ArtistRow(artist: artist)
                            }
                            .listRowInsets(EdgeInsets())
                        }
                    } header: {
                        Text(section.letter)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.primary)
                            .id(section.letter)
                    }
                }

                if isLoadingMore {
                    Section {
                        HStack(spacing: 8) {
                            ProgressView()
                                .tint(.black)
                            Text("Loading more artists...")
                                .font(.system(size: 13))
                                .foregroundStyle(Color.whitneyMediumGray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    .listRowInsets(EdgeInsets())
                }
            }
            .listStyle(.plain)
            .overlay(alignment: .trailing) {
                sectionIndexOverlay(proxy: proxy)
            }
        }
    }

    private func sectionIndexOverlay(proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 1) {
            ForEach(sectionIndex, id: \.self) { letter in
                Button {
                    withAnimation {
                        proxy.scrollTo(letter, anchor: .top)
                    }
                } label: {
                    Text(letter)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color.whitneyMediumGray)
                        .frame(width: 16, height: 14)
                }
            }
        }
        .padding(.trailing, 4)
    }
}
