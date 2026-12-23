import Combine
import SwiftUI

struct MainDetails: View {
    @EnvironmentObject var model: TasksModel
    @AppStorage("did_show_swipe_hint") private var didShowSwipeHint = false
    @Environment(\.dismiss) private var dismiss

    let listID: UUID

    @State private var addRoute: AddTaskRoute? = nil

    private var parent: ParentList? {
        model.lists.first { $0.id == listID }
    }

    private var sublists: [Sublist] {
        (parent?.sublists ?? []).sorted { date(of: $0) > date(of: $1) }
    }

    private func date(of sub: Sublist) -> Date {
        sub.createdAt ?? parent?.createdAt ?? .distantPast
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(
                title: parent?.createdAt.shortText ?? "",
                onBack: { dismiss() }
            )
            .overlay(alignment: .trailing) {
                if let parent {
                    FavoriteButton(isOn: parent.isFavorite) {
                        model.toggleFavorite(id: listID)
                    }
                    .padding(.trailing, Theme.side)
                }
            }

            Text(parent?.title ?? "")
                .font(.system(size: 30, weight: .black))
                .foregroundColor(Theme.text)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.side)
                .padding(.vertical, 12)

            Button {
                addRoute = .init(mode: .createSublist(parentID: listID))
            } label: {
                Label("Add Gratitude", systemImage: "plus")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, Theme.side)
            .padding(.bottom, 12)

            if sublists.isEmpty {
                Spacer()
                EmptyStateView(
                    symbol: "square.and.pencil",
                    text: "Your list is empty"
                )
                Spacer()
                Spacer()
            } else {
                if !didShowSwipeHint { swipeHint }
                entries
            }
        }
        .background(AppBackground())
        .fullScreenCover(item: $addRoute) { route in
            AddGratitude(mode: route.mode)
                .environmentObject(model)
        }
    }

    private var swipeHint: some View {
        HStack(spacing: 12) {
            Image(systemName: "hand.draw.fill")
                .font(.system(size: 22))
                .foregroundColor(Theme.accent)
            Text("Swipe left to delete an entry.\nSwipe right to edit it.")
                .font(.system(size: 13))
                .foregroundColor(Theme.textSecondary)
            Spacer()
        }
        .padding(.horizontal, Theme.side)
        .padding(.bottom, 8)
        .task {
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            withAnimation { didShowSwipeHint = true }
        }
    }

    private var entries: some View {
        List {
            ForEach(sublists) { sub in
                VStack(alignment: .leading, spacing: 4) {
                    Text(sub.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.text)
                    Text(date(of: sub).shortText)
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 58,
                        alignment: .leading
                    )
                    .cardSurface()
                    .cardListRow()
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            withAnimation {
                                model.deleteSublist(
                                    parentID: listID,
                                    subID: sub.id
                                )
                            }
                        } label: {
                            Label("Delete", systemImage: "trash.fill")
                        }
                        .tint(Theme.danger)
                    }
                    .swipeActions(edge: .leading, allowsFullSwipe: false) {
                        Button {
                            addRoute = .init(
                                mode: .editSublist(
                                    parentID: listID,
                                    sublist: sub
                                )
                            )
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
