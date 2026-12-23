import Combine
import SwiftUI

/// Усі списки: свайп ліворуч видаляє, праворуч редагує.
struct ListsView: View {
    @EnvironmentObject var model: TasksModel
    @Binding var favoritesOnly: Bool

    var onCreate: () -> Void
    var onEdit: (ParentList) -> Void
    var onDelete: (ParentList) -> Void
    var onOpen: (UUID) -> Void

    @State private var showSearch = false

    private var items: [ParentList] {
        favoritesOnly ? model.favorites : model.lists
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "My Lists")
                .overlay {
                    HStack {
                        headerButton("magnifyingglass", "Search") {
                            showSearch = true
                        }
                        Spacer()
                        headerButton("plus", "New list", action: onCreate)
                    }
                    .padding(.horizontal, 10)
                }

            Picker("Filter", selection: $favoritesOnly) {
                Text("All").tag(false)
                Text("Favorites").tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, Theme.side)
            .padding(.bottom, 12)

            if items.isEmpty {
                Spacer()
                EmptyStateView(
                    symbol: favoritesOnly ? "star.fill" : nil,
                    text: favoritesOnly
                        ? "No favorites yet" : "Your list is empty"
                )
                Spacer()
                Spacer()
            } else {
                List {
                    ForEach(items) { list in
                        ListRow(
                            list: list,
                            onOpen: { onOpen(list.id) },
                            onFavorite: {
                                withAnimation {
                                    model.toggleFavorite(id: list.id)
                                }
                            }
                        )
                        .cardListRow()
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                onDelete(list)
                            } label: {
                                Label("Delete", systemImage: "trash.fill")
                            }
                            .tint(Theme.danger)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button {
                                onEdit(list)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(Theme.violet)
                        }
                    }
                }
                .cardListStyle()
            }
        }
        .fullScreenCover(isPresented: $showSearch) {
            SearchView().environmentObject(model)
        }
    }

    private func headerButton(
        _ symbol: String,
        _ label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(Theme.accent)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private struct ListRow: View {
    let list: ParentList
    let onOpen: () -> Void
    let onFavorite: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Text("\(list.sublists.count)")
                .font(.system(size: 16, weight: .black))
                .foregroundColor(Theme.text)
                .frame(width: 42, height: 42)
                .background(Theme.cardGradient(for: list.id))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(list.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.text)
                    .lineLimit(1)
                Text(list.createdAt.shortText)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
            FavoriteButton(isOn: list.isFavorite, action: onFavorite)
        }
        .padding(.horizontal, 12)
        .frame(height: 66)
        .cardSurface()
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
    }
}

extension View {
    func cardSurface() -> some View {
        background(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Theme.stroke, lineWidth: 1)
        )
    }

    func cardListRow() -> some View {
        listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(
                EdgeInsets(
                    top: 0,
                    leading: Theme.side,
                    bottom: 0,
                    trailing: Theme.side
                )
            )
    }

    func cardListStyle() -> some View {
        listStyle(.plain)
            .scrollContentBackground(.hidden)
            .listRowSpacing(10)
            .contentMargins(.vertical, 8, for: .scrollContent)
    }
}

#Preview {
    ListsView(
        favoritesOnly: .constant(false),
        onCreate: {},
        onEdit: { _ in },
        onDelete: { _ in },
        onOpen: { _ in }
    )
    .environmentObject(TasksModel())
    .background(AppBackground())
}
