import Combine
import Foundation
import SwiftUI

struct Sublist: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    // Optional, щоб читалися дані, збережені попередньою версією.
    var createdAt: Date?

    init(id: UUID = UUID(), title: String, createdAt: Date? = Date()) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
    }
}

struct ParentList: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var createdAt: Date
    var sublists: [Sublist]
    // Optional, щоб читалися дані, збережені попередньою версією.
    var favorite: Bool?

    /// Службовий список, куди потрапляють швидкі записи без теми.
    var daily: Bool?

    var isFavorite: Bool { favorite ?? false }
    var isDaily: Bool { daily ?? false }

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date = Date(),
        sublists: [Sublist] = []
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.sublists = sublists
    }
}

struct RecentEntry: Identifiable {
    let id: UUID
    let listID: UUID
    let text: String
    let listTitle: String
    let date: Date
}

enum ListsStore {
    private static let key = "saved_parent_sublists_v1"

    static func save(_ lists: [ParentList]) {
        let data = try? JSONEncoder().encode(lists)
        UserDefaults.standard.set(data, forKey: key)
    }
    static func load() -> [ParentList] {
        guard let data = UserDefaults.standard.data(forKey: key),
            let items = try? JSONDecoder().decode([ParentList].self, from: data)
        else { return [] }
        return items
    }
    static func clear() { UserDefaults.standard.removeObject(forKey: key) }
}

final class TasksModel: ObservableObject {
    @Published var lists: [ParentList] = ListsStore.load() {
        didSet { ListsStore.save(lists) }
    }

    func addList(title: String) {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        lists.append(ParentList(title: t))
    }

    func deleteList(id: UUID) {
        lists.removeAll { $0.id == id }
    }

    func editListTitle(id: UUID, newTitle: String) {
        guard let i = lists.firstIndex(where: { $0.id == id }) else { return }
        lists[i].title = newTitle
    }

    func toggleFavorite(id: UUID) {
        guard let i = lists.firstIndex(where: { $0.id == id }) else { return }
        lists[i].favorite = !lists[i].isFavorite
    }

    var favorites: [ParentList] { lists.filter(\.isFavorite) }

    /// Усі записи, найновіші спочатку.
    var allEntries: [RecentEntry] {
        let all = lists.flatMap { list in
            list.sublists.map {
                RecentEntry(
                    id: $0.id,
                    listID: list.id,
                    text: $0.title,
                    listTitle: list.title,
                    date: $0.createdAt ?? list.createdAt
                )
            }
        }
        return all.sorted { $0.date > $1.date }
    }

    var recentEntries: [RecentEntry] { Array(allEntries.prefix(10)) }

    var entriesByDay: [Date: [RecentEntry]] {
        Dictionary(grouping: allEntries) {
            Calendar.current.startOfDay(for: $0.date)
        }
    }

    var todayEntries: [RecentEntry] {
        allEntries.filter { Calendar.current.isDateInToday($0.date) }
    }

    /// Швидкий запис: у вибрану тему або в список «Daily».
    func addEntries(_ texts: [String], day: Date, topicID: UUID?) {
        let clean =
            texts
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !clean.isEmpty else { return }

        let cal = Calendar.current
        let date =
            cal.isDateInToday(day)
            ? Date()
            : cal.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        let entries = clean.map { Sublist(title: $0, createdAt: date) }

        var updated = lists
        if let topicID,
            let i = updated.firstIndex(where: { $0.id == topicID })
        {
            updated[i].sublists += entries
        } else if let i = updated.firstIndex(where: \.isDaily) {
            updated[i].sublists += entries
        } else {
            var list = ParentList(title: "Daily", sublists: entries)
            list.daily = true
            updated.append(list)
        }
        lists = updated
    }

    /// Скільки днів поспіль користувач робив записи.
    var streak: Int {
        let cal = Calendar.current
        let days = Set(entriesByDay.keys)

        var day = cal.startOfDay(for: Date())
        if !days.contains(day) {
            // Сьогодні ще нема записів: серія не перервана до кінця дня.
            day = cal.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day)
            else { break }
            day = prev
        }
        return count
    }

    func addSublist(parentID: UUID, title: String) {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, let i = lists.firstIndex(where: { $0.id == parentID })
        else { return }
        lists[i].sublists.append(Sublist(title: t))
    }

    func deleteSublist(parentID: UUID, subID: UUID) {
        guard let i = lists.firstIndex(where: { $0.id == parentID }) else {
            return
        }
        lists[i].sublists.removeAll { $0.id == subID }
    }

    func editSublistTitle(parentID: UUID, subID: UUID, newTitle: String) {
        guard let i = lists.firstIndex(where: { $0.id == parentID }) else {
            return
        }
        guard let j = lists[i].sublists.firstIndex(where: { $0.id == subID })
        else { return }
        lists[i].sublists[j].title = newTitle
    }
}
