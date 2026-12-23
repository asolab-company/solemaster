import SwiftUI

struct LoadingView: View {
    var onFinish: () -> Void
    @State private var progress: CGFloat = 0

    private let duration: Double = 1.5

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            HeroArt(size: 120)
            Wordmark(size: 36)
            Spacer()

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.stroke)
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 6)
            .padding(.horizontal, 80)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppBackground())
        .task {
            withAnimation(.linear(duration: duration)) { progress = 1 }
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            onFinish()
        }
    }
}

#Preview {
    LoadingView {}
}
