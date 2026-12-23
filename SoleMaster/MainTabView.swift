import Combine
import SwiftUI
import UIKit

enum AppTab { case home, calendar, lists, settings }

struct QuickRoute: Identifiable {
    let id = UUID()
    let day: Date
}

struct MainTabView: View {
    @EnvironmentObject var model: TasksModel
    @EnvironmentObject var reminder: ReminderManager
    @Environment(\.openURL) private var openURL
    @AppStorage("did_offer_reminder") private var didOfferReminder = false

    @State private var tab: AppTab = .home
    @State private var quickRoute: QuickRoute? = nil
    @State private var listToDelete: ParentList? = nil
    @State private var offerReminder = false
    @State private var favoritesOnly = false
    @State private var addRoute: AddTaskRoute? = nil
    @State private var detailRoute: DetailRoute? = nil

    var body: some View {
        withScreens
        .alert("Remind you every day?", isPresented: $offerReminder) {
            Button("Not now", role: .cancel) {}
            Button("Remind me") { Task { await reminder.enable() } }
        } message: {
            Text("Every evening at 20:00. You can change the time in Settings.")
        }
        .alert(
            "Notifications are off",
            isPresented: $reminder.permissionDenied
        ) {
            Button("Cancel", role: .cancel) {}
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
        } message: {
            Text("Allow notifications in iOS Settings to get reminders.")
        }
        .alert(
            "Delete this list?",
            isPresented: Binding(
                get: { listToDelete != nil },
                set: { if !$0 { listToDelete = nil } }
            ),
            presenting: listToDelete
        ) { list in
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                withAnimation { model.deleteList(id: list.id) }
            }
        } message: { list in
            Text(
                "\"\(list.title)\" and all its entries (\(list.sublists.count)) will be deleted."
            )
        }
    }

    private var withScreens: some View {
        layout
        .fullScreenCover(item: $addRoute) { route in
            AddGratitude(mode: route.mode).environmentObject(model)
        }
        .fullScreenCover(item: $detailRoute) { route in
            MainDetails(listID: route.listID).environmentObject(model)
        }
        .fullScreenCover(
            item: $quickRoute,
            onDismiss: {
                // Пропонуємо нагадування один раз, після першого запису.
                guard !didOfferReminder, !reminder.isOn,
                    !model.todayEntries.isEmpty
                else { return }
                didOfferReminder = true
                offerReminder = true
            }
        ) { route in
            QuickEntryView(day: route.day).environmentObject(model)
        }
    }

    private var layout: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case .home:
                    MainView(
                        onWrite: { quickRoute = .init(day: Date()) },
                        onCreateList: { addRoute = .init(mode: .createList) },
                        onShowCalendar: { tab = .calendar },
                        onDelete: { listToDelete = $0 },
                        onEdit: { addRoute = .init(mode: .editList($0)) },
                        onOpen: { detailRoute = .init(listID: $0) },
                        onShowLists: { onlyFavorites in
                            favoritesOnly = onlyFavorites
                            tab = .lists
                        }
                    )
                case .calendar:
                    CalendarView(
                        onWrite: { quickRoute = .init(day: $0) },
                        onOpen: { detailRoute = .init(listID: $0) }
                    )
                case .lists:
                    ListsView(
                        favoritesOnly: $favoritesOnly,
                        onCreate: { addRoute = .init(mode: .createList) },
                        onEdit: { addRoute = .init(mode: .editList($0)) },
                        onDelete: { listToDelete = $0 },
                        onOpen: { detailRoute = .init(listID: $0) }
                    )
                case .settings:
                    SettingView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomBar
        }
        .background(AppBackground())
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bottomBar: some View {
        HStack(alignment: .bottom, spacing: 0) {
            tabButton(.home, "Home", "house.fill")
            tabButton(.calendar, "Calendar", "calendar")
            barButton("Write", "plus.circle.fill", color: Theme.accent) {
                quickRoute = .init(day: Date())
            }
            tabButton(.lists, "Lists", "rectangle.stack.fill")
            tabButton(.settings, "Settings", "gearshape.fill")
        }
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(Theme.bar.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.stroke.opacity(0.6)).frame(height: 1)
        }
    }

    private func tabButton(
        _ target: AppTab,
        _ title: String,
        _ symbol: String
    ) -> some View {
        barButton(
            title,
            symbol,
            color: tab == target ? Theme.text : Theme.textSecondary.opacity(0.7)
        ) {
            if target == .lists { favoritesOnly = false }
            tab = target
        }
        .accessibilityAddTraits(tab == target ? .isSelected : [])
    }

    private func barButton(
        _ title: String,
        _ symbol: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .semibold))
                    .frame(height: 26)
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MainTabView()
        .environmentObject(TasksModel())
        .environmentObject(ReminderManager())
}
