import SwiftUI

struct AsyncImageView: View {
    let url: URL?

    var body: some View {
        if let url {
            CachedAsyncImage(url: url)
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color.whitneyLightGray)
            .aspectRatio(4.0 / 3.0, contentMode: .fit)
            .overlay {
                Image(systemName: "photo")
                    .font(.system(size: 32))
                    .foregroundStyle(Color.whitneyMediumGray)
            }
    }
}

private struct CachedAsyncImage: View {
    let url: URL

    @State private var image: UIImage?
    @State private var isLoading = true

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if isLoading {
                Rectangle()
                    .fill(Color.whitneyLightGray)
                    .aspectRatio(4.0 / 3.0, contentMode: .fit)
                    .overlay {
                        ProgressView()
                            .tint(Color.whitneyMediumGray)
                    }
            } else {
                Rectangle()
                    .fill(Color.whitneyLightGray)
                    .aspectRatio(4.0 / 3.0, contentMode: .fit)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.whitneyMediumGray)
                    }
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private func loadImage() async {
        let key = url.absoluteString
        if let cached = ImageCache.shared.image(for: key) {
            self.image = cached
            self.isLoading = false
            return
        }

        isLoading = true
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let uiImage = UIImage(data: data) {
                ImageCache.shared.setImage(uiImage, for: key)
                self.image = uiImage
            }
        } catch {
            // Silently fail - show placeholder
        }
        isLoading = false
    }
}
