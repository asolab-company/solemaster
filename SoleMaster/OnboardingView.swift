import SwiftUI

struct OnboardingView: View {
    var onContinue: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            Wordmark(size: 24)
                .padding(.top, 24)

            Spacer(minLength: 16)
            HeroArt(size: Device.isSmall ? 120 : 170)
            Spacer(minLength: 16)

            VStack(spacing: 14) {
                Text("Find joy in everyday moments")
                    .font(
                        .system(size: Device.isSmall ? 26 : 32, weight: .black)
                    )
                    .foregroundColor(Theme.text)

                Text("\(Theme.appName) helps you focus on the positive side of life.")
                    .font(
                        .system(size: Device.isSmall ? 16 : 18, weight: .bold)
                    )
                    .foregroundColor(Theme.accent)

                Text(
                    "Write down a few things you’re thankful for each day and see how your mindset starts to change — more peace, more happiness, more you."
                )
                .font(.system(size: Device.isSmall ? 14 : 16))
                .foregroundColor(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 28)

            Button("Continue") { onContinue() }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.bottom, 14)

            TermsFooter()
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackground())
    }
}

private struct TermsFooter: View {
    @State private var legal: LegalDocument? = nil

    var body: some View {
        VStack(spacing: 2) {
            Text("By proceeding you accept our")
                .foregroundColor(Theme.textSecondary)

            HStack(spacing: 5) {
                link("Terms of Use", .terms)
                Text("and").foregroundColor(Theme.textSecondary)
                link("Privacy Policy", .privacy)
            }
        }
        .font(.footnote)
        .frame(maxWidth: .infinity)
        .fullScreenCover(item: $legal) { LegalView(document: $0) }
    }

    private func link(_ title: String, _ document: LegalDocument) -> some View {
        Button {
            legal = document
        } label: {
            Text(title)
                .underline()
                .foregroundColor(Theme.accent)
                .padding(.vertical, 6)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView {

    }

}
