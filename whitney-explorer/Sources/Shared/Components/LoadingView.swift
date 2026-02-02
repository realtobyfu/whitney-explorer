import SwiftUI

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
                .tint(.black)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
