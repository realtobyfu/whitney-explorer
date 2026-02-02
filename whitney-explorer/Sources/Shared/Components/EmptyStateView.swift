import SwiftUI

struct EmptyStateView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Text("W")
                .font(.system(size: 48, weight: .black))
                .foregroundStyle(Color.whitneyLightGray)

            Text(message)
                .font(.system(size: 16))
                .foregroundStyle(Color.whitneyMediumGray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
