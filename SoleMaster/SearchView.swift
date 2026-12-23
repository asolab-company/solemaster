import Combine
import SwiftUI

struct SearchView: View {
    @EnvironmentObject var model: TasksModel
    @Environment(\.dismiss) private var dismiss
    @State private var detailRoute: DetailRoute? = nil

    @State private var query = ""

    private struct Hit: Identifiable {
        let id: UUID
        let listID: UUID
        let title: String
        let subtitle: String
    }

    private var trimmed: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hits: [Hit] {
        guard !trimmed.isEmpty else { return [] }
        var result: [Hit] = []
        for list in model.lists {
            if list.title.localizedCaseInsensitiveContains(trimmed) {
                result.append(
                    Hit(
                        id: list.id,
                        listID: list.id,
                        title: list.title,
                        subtitle: "List"
                    )
                )
            }
            for sub in list.sublists
            where sub.title.localizedCaseInsensitiveContains(trimmed) {
                result.append(
                    Hit(
                        id: sub.id,
                        listID: list.id,
                        title: sub.title,
                        subtitle: list.title
                    )
                )
            }
        }
        return result
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Search", onBack: { dismiss() })

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Theme.textSecondary)
                TextField(
                    "",
                    text: $query,
                    prompt: Text("Lists and entries")
                        .foregroundColor(Theme.textSecondary)
                )
                .foregroundColor(Theme.text)
                .autocorrectionDisabled()
                .submitLabel(.search)
                if !query.isEmpty {
                    Button {
                        query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .accessibilityLabel("Clear")
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .cardSurface()
            .padding(.horizontal, Theme.side)
            .padding(.bottom, 12)

            if hits.isEmpty {
                EmptyStateView(
                    symbol: "magnifyingglass",
                    text: trimmed.isEmpty
                        ? "Find any list or entry" : "Nothing found"
                )
                .padding(.top, 40)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(hits) { hit in
                            Button {
                                detailRoute = .init(listID: hit.listID)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(hit.title)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Theme.text)
                                        .multilineTextAlignment(.leading)
                                    Text(hit.subtitle)
                                        .font(.system(size: 13))
                                        .foregroundColor(Theme.accent)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .cardSurface()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, Theme.side)
                    .padding(.bottom, 20)
                }
                .scrollDismissesKeyboard(.immediately)
            }
        }
        .background(AppBackground())
        .fullScreenCover(item: $detailRoute) { route in
            MainDetails(listID: route.listID).environmentObject(model)
        }
    }
}

#Preview {
    SearchView().environmentObject(TasksModel())
}
