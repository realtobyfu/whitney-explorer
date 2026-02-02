import SwiftUI

struct WhitneyTitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 28, weight: .bold))
            .foregroundStyle(.primary)
    }
}

struct WhitneySubtitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(.primary)
    }
}

struct WhitneyBody: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 15))
            .foregroundStyle(.primary)
    }
}

struct WhitneyCaption: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 13))
            .foregroundStyle(Color.whitneyMediumGray)
    }
}

struct WhitneyDetailLabel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Color.whitneyMediumGray)
            .textCase(.uppercase)
            .tracking(0.5)
    }
}

extension View {
    func whitneyTitle() -> some View { modifier(WhitneyTitle()) }
    func whitneySubtitle() -> some View { modifier(WhitneySubtitle()) }
    func whitneyBody() -> some View { modifier(WhitneyBody()) }
    func whitneyCaption() -> some View { modifier(WhitneyCaption()) }
    func whitneyDetailLabel() -> some View { modifier(WhitneyDetailLabel()) }
}
