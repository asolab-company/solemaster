import SwiftUI

/// Єдине місце для кольорів і базових елементів стилю.
enum Theme {
    // Фон
    static let bgTop = Color(hex: "0B0912")
    static let bgBottom = Color(hex: "2E1A5E")
    static let bar = Color(hex: "0B0912")

    // Поверхні
    static let surface = Color(hex: "1C162B")
    static let stroke = Color(hex: "3B2F5C")

    // Акценти
    static let accent = Color(hex: "FFB547")
    static let accentPressed = Color(hex: "E0962A")
    static let onAccent = Color(hex: "1A1206")
    static let brandRed = Color(hex: "FF3B4A")
    static let navy = Color(hex: "061732")
    static let violet = Color(hex: "7C5CFF")
    static let danger = Color(hex: "D6455D")

    // Текст
    static let text = Color.white
    static let textSecondary = Color(hex: "B9B0CF")

    static let corner: CGFloat = 12
    static let side: CGFloat = 20

    static let appName = "Sole Master"

    private static let cardPalettes: [[Color]] = [
        [Color(hex: "6A48D7"), Color(hex: "2C1A66")],
        [Color(hex: "1F7A8C"), Color(hex: "12303F")],
        [Color(hex: "8A3F7D"), Color(hex: "351539")],
        [Color(hex: "3D5BBF"), Color(hex: "172452")],
    ]

    /// Сталий колір картки для кожного списку.
    static func cardGradient(for id: UUID) -> LinearGradient {
        let sum = id.uuidString.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return LinearGradient(
            colors: cardPalettes[sum % cardPalettes.count],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct AppBackground: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Theme.bgTop, location: 0),
                .init(color: Theme.bgTop, location: 0.45),
                .init(color: Theme.bgBottom, location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct Wordmark: View {
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: size * 0.25) {
            Text("SOLE").foregroundColor(Theme.text)
            Text("MASTER").foregroundColor(Theme.brandRed)
        }
        .font(.system(size: size, weight: .black, design: .rounded))
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Theme.appName)
    }
}

/// Ілюстрація банера, намальована кодом.
struct HeroArt: View {
    /// Без символу показується монограма SM.
    var symbol: String? = nil
    var size: CGFloat = 130

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.violet.opacity(0.55))
                .frame(width: size * 1.35, height: size * 1.35)
                .blur(radius: size * 0.35)

            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .fill(Theme.violet.opacity(0.35))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-14))

            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: symbol == nil
                            ? [Theme.navy, Theme.navy]
                            : [Color(hex: "8E6BFF"), Color(hex: "3A2391")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: size * 0.24,
                        style: .continuous
                    )
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(6))

            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.46, weight: .bold))
                    .foregroundColor(Theme.accent)
            } else {
                // Ті самі кольори, що й на іконці додатка.
                HStack(spacing: 0) {
                    Text("S").foregroundColor(.white)
                    Text("M").foregroundColor(Theme.brandRed)
                }
                .font(
                    .system(size: size * 0.42, weight: .black, design: .rounded)
                )
            }

            Image(systemName: "sparkle")
                .font(.system(size: size * 0.16))
                .foregroundColor(Theme.accent)
                .offset(x: size * 0.8, y: -size * 0.38)

            Image(systemName: "sparkle")
                .font(.system(size: size * 0.1))
                .foregroundColor(.white.opacity(0.8))
                .offset(x: -size * 0.8, y: size * 0.25)
        }
        .frame(height: size * 1.35)
        .accessibilityHidden(true)
    }
}

struct EmptyStateView: View {
    var symbol: String? = nil
    let text: String

    var body: some View {
        VStack(spacing: 16) {
            HeroArt(symbol: symbol, size: 90)
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity)
    }
}

/// Шапка внутрішніх екранів.
struct ScreenHeader: View {
    let title: String
    var onBack: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.text)
                .lineLimit(1)
                .padding(.horizontal, 50)

            if let onBack {
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .heavy))
                            .foregroundColor(Theme.text)
                            .frame(width: 44, height: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Back")
                    Spacer()
                }
            }
        }
        .frame(height: 52)
        .padding(.horizontal, Theme.side)
    }
}

extension Date {
    var shortText: String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "dd.MM.yyyy"
        return df.string(from: self)
    }
}
