import Combine
import SwiftUI

struct MainView: View {
    @EnvironmentObject var model: TasksModel

    var onWrite: () -> Void = {}
    var onCreateList: () -> Void = {}
    var onShowCalendar: () -> Void = {}
    var onDelete: (ParentList) -> Void = { _ in }
    var onEdit: (ParentList) -> Void = { _ in }
    var onOpen: (UUID) -> Void = { _ in }
    var onShowLists: (_ favoritesOnly: Bool) -> Void = { _ in }

    @State private var page = 0

    private static let thoughts = [
        "Small good things count too.",
        "Notice one thing that went right today.",
        "Someone made your day easier. Who was it?",
        "What made you smile this morning?",
        "Quiet moments are worth writing down.",
        "Look back at how far you have come.",
        "Name one comfort you usually overlook.",
    ]

    private var thoughtOfTheDay: String {
        let day =
            Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return Self.thoughts[day % Self.thoughts.count]
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    hero
                    today
                    favorites
                    recent
                    myLists
                }
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: Header

    private var header: some View {
        HStack {
            Wordmark(size: 22)
            Spacer()
            Button(action: onWrite) {
                Label("Write", systemImage: "square.and.pencil")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.onAccent)
                    .padding(.horizontal, 16)
                    .frame(height: 38)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Theme.accent)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.side)
        .frame(height: 56)
    }

    // MARK: Hero

    private var streakTitle: String {
        switch model.streak {
        case 0: return "Start your streak"
        case 1: return "1 day in a row"
        default: return "\(model.streak) days in a row"
        }
    }

    private var hero: some View {
        VStack(spacing: 16) {
            TabView(selection: $page) {
                HeroSlide(
                    symbol: nil,
                    title: "Thought of the day",
                    subtitle: thoughtOfTheDay
                )
                .tag(0)
                HeroSlide(
                    symbol: "flame.fill",
                    title: streakTitle,
                    subtitle: "Write something every day to keep it going"
                )
                .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 290)

            HStack(spacing: 10) {
                Button("Write Today", action: onWrite)
                    .buttonStyle(PrimaryButtonStyle())
                Button("Calendar", action: onShowCalendar)
                    .buttonStyle(SecondaryButtonStyle())
            }
            .padding(.horizontal, Theme.side)

            HStack(spacing: 8) {
                ForEach(0..<2, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? Theme.accent : Theme.stroke)
                        .frame(width: i == page ? 20 : 8, height: 8)
                }
            }
            .animation(.easeOut(duration: 0.2), value: page)
            .accessibilityHidden(true)
        }
    }

    // MARK: Today

    private var today: some View {
        let entries = Array(model.todayEntries.prefix(3))

        return VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "What are you grateful for today?")
            Button(action: onWrite) {
                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { i in
                        if i > 0 {
                            Rectangle().fill(Theme.stroke).frame(height: 1)
                        }
                        TodayRow(
                            number: i + 1,
                            text: i < entries.count ? entries[i].text : nil
                        )
                    }
                }
                .cardSurface()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Theme.side)
        }
    }

    // MARK: Sections

    private var favorites: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: "Favorites",
                onShowAll: model.favorites.isEmpty
                    ? nil : { onShowLists(true) }
            )
            if model.favorites.isEmpty {
                HintCard(text: "Tap the star on a list to keep it here.")
            } else {
                cardRow(model.favorites)
            }
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Recent")
            if model.recentEntries.isEmpty {
                HintCard(text: "Your latest entries will appear here.")
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        ForEach(model.recentEntries) { entry in
                            Button {
                                onOpen(entry.listID)
                            } label: {
                                RecentCard(entry: entry)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, Theme.side)
                }
                .scrollIndicators(.hidden)
            }
        }
    }

    private var myLists: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(
                title: "My Lists",
                onShowAll: model.lists.isEmpty ? nil : { onShowLists(false) }
            )
            if model.lists.isEmpty {
                Button(action: onCreateList) {
                    HintCard(text: "Create a topic: family, work, travel...")
                }
                .buttonStyle(.plain)
            } else {
                cardRow(Array(model.lists.reversed()))
            }
        }
    }

    private func cardRow(_ lists: [ParentList]) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(lists) { list in
                    ListCard(
                        list: list,
                        onOpen: { onOpen(list.id) },
                        onFavorite: {
                            withAnimation { model.toggleFavorite(id: list.id) }
                        }
                    )
                    .contextMenu {
                        Button {
                            onEdit(list)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            onDelete(list)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.side)
        }
        .scrollIndicators(.hidden)
    }
}

private struct HeroSlide: View {
    let symbol: String?
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 10) {
            HeroArt(symbol: symbol, size: 130)
                .padding(.bottom, 10)
            Text(title)
                .font(.system(size: 26, weight: .black))
                .foregroundColor(Theme.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(subtitle)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.textSecondary)
                .lineLimit(2)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct TodayRow: View {
    let number: Int
    let text: String?

    var body: some View {
        HStack(spacing: 14) {
            if text != nil {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.accent)
                    .frame(width: 24)
            } else {
                Text("\(number)")
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(Theme.accent)
                    .frame(width: 24)
            }
            Text(text ?? "Tap to write")
                .font(.system(size: 16, weight: text == nil ? .regular : .semibold))
                .foregroundColor(text == nil ? Theme.textSecondary : Theme.text)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .frame(height: 52)
    }
}

private struct SectionTitle: View {
    let title: String
    var onShowAll: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.text)
            Spacer()
            if let onShowAll {
                Button(action: onShowAll) {
                    HStack(spacing: 6) {
                        Text("Show all")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Theme.side)
    }
}

private struct HintCard: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 15))
            .foregroundColor(Theme.textSecondary)
            .frame(maxWidth: .infinity, minHeight: 72)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    .fill(Theme.surface.opacity(0.7))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    .stroke(
                        Theme.stroke,
                        style: StrokeStyle(lineWidth: 1, dash: [5])
                    )
            )
            .padding(.horizontal, Theme.side)
    }
}

private struct ListCard: View {
    let list: ParentList
    let onOpen: () -> Void
    let onFavorite: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 4) {
                Spacer()
                Text(list.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Theme.text)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("Entries: \(list.sublists.count)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(14)
            .frame(width: 180, height: 116, alignment: .bottomLeading)
            .background(Theme.cardGradient(for: list.id))
            .clipShape(
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            FavoriteButton(isOn: list.isFavorite, action: onFavorite)
                .padding(4)
        }
    }
}

struct FavoriteButton: View {
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isOn ? "star.fill" : "star")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(isOn ? Theme.accent : .white)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.black.opacity(0.35)))
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isOn ? "Remove from favorites" : "Add to favorites")
    }
}

private struct RecentCard: View {
    let entry: RecentEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.text)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.text)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Text(entry.listTitle)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Theme.accent)
                .lineLimit(1)
            Text(entry.date.shortText)
                .font(.system(size: 12))
                .foregroundColor(Theme.textSecondary)
        }
        .padding(14)
        .frame(width: 180, height: 116, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Theme.stroke, lineWidth: 1)
        )
    }
}

#Preview {
    MainView()
        .environmentObject(TasksModel())
        .background(AppBackground())
}
