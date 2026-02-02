import SwiftUI

struct ArtistDetailView: View {
    let artistId: String
    @State private var artist: Artist?
    @State private var artworks: [Artwork] = []
    @State private var exhibitions: [Exhibition] = []
    @State private var isLoading = true
    @State private var error: Error?
    private let apiClient: APIClientProtocol = WhitneyAPIClient()

    var body: some View {
        Group {
            if isLoading {
                LoadingView()
            } else if let error {
                ErrorView(message: error.localizedDescription) {
                    Task { await loadData() }
                }
            } else if let artist {
                contentView(artist: artist)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadData()
        }
    }

    private func contentView(artist: Artist) -> some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 8) {
                    Text(artist.displayName)
                        .whitneyTitle()
                        .multilineTextAlignment(.center)

                    if let date = artist.displayDate {
                        Text(date)
                            .whitneyCaption()
                    }
                }
                .padding(.top, 24)
                .frame(maxWidth: .infinity)

                // Biography
                if let bio = artist.biography, !bio.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Biography")
                            .whitneyDetailLabel()

                        Text(strippedHTML(bio))
                            .whitneyBody()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                }

                // Artworks Section
                if !artworks.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Artworks")
                            .whitneyDetailLabel()
                            .padding(.horizontal, 20)

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 12) {
                                ForEach(artworks) { artwork in
                                    NavigationLink(value: artwork) {
                                        artworkThumbnail(artwork)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }

                // Exhibitions Section
                if !exhibitions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Exhibitions")
                            .whitneyDetailLabel()
                            .padding(.horizontal, 20)

                        VStack(spacing: 0) {
                            ForEach(exhibitions) { exhibition in
                                NavigationLink(value: exhibition) {
                                    exhibitionRow(exhibition)
                                }
                                .buttonStyle(.plain)
                                Divider()
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .padding(.bottom, 32)
        }
    }

    private func artworkThumbnail(_ artwork: Artwork) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImageView(url: artwork.primaryImageURL)
                .frame(width: 140)
                .clipShape(RoundedRectangle(cornerRadius: 4))

            Text(artwork.title)
                .font(.system(size: 12))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(width: 140, alignment: .leading)
        }
    }

    private func exhibitionRow(_ exhibition: Exhibition) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(exhibition.title)
                    .font(.system(size: 15))
                    .foregroundStyle(.primary)
                Text(exhibition.dateRangeText)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.whitneyMediumGray)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(Color.whitneyMediumGray)
        }
        .padding(.vertical, 10)
    }

    private func loadData() async {
        isLoading = true
        error = nil
        do {
            async let fetchArtist = apiClient.fetchArtist(id: artistId)
            async let fetchArtworks = apiClient.fetchArtistArtworks(id: artistId)
            async let fetchExhibitions = apiClient.fetchArtistExhibitions(id: artistId)

            let (loadedArtist, loadedArtworks, loadedExhibitions) = try await (
                fetchArtist, fetchArtworks, fetchExhibitions
            )
            artist = loadedArtist
            artworks = loadedArtworks
            exhibitions = loadedExhibitions
        } catch {
            self.error = error
        }
        isLoading = false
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
