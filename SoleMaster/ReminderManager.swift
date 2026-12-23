import Combine
import Foundation
import UserNotifications

/// Щоденне локальне нагадування. Сервер не потрібен.
final class ReminderManager: ObservableObject {
    @Published private(set) var isOn: Bool
    @Published private(set) var minutes: Int
    @Published var permissionDenied = false

    private static let notificationID = "daily_gratitude_reminder"
    private static let onKey = "reminder_on"
    private static let minutesKey = "reminder_minutes"

    init() {
        let defaults = UserDefaults.standard
        isOn = defaults.bool(forKey: Self.onKey)
        // Типовий час: 20:00.
        minutes = defaults.object(forKey: Self.minutesKey) as? Int ?? 20 * 60
    }

    var time: Date {
        Calendar.current.date(
            bySettingHour: minutes / 60,
            minute: minutes % 60,
            second: 0,
            of: Date()
        ) ?? Date()
    }

    func enable() async {
        let center = UNUserNotificationCenter.current()
        let granted =
            (try? await center.requestAuthorization(options: [.alert, .sound]))
            ?? false
        guard granted else {
            store(on: false)
            permissionDenied = true
            return
        }
        store(on: true)
        await schedule()
    }

    func disable() {
        store(on: false)
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [Self.notificationID])
    }

    func setTime(_ date: Date) async {
        let parts = Calendar.current.dateComponents(
            [.hour, .minute],
            from: date
        )
        minutes = (parts.hour ?? 20) * 60 + (parts.minute ?? 0)
        UserDefaults.standard.set(minutes, forKey: Self.minutesKey)
        if isOn { await schedule() }
    }

    /// Якщо дозвіл забрали в налаштуваннях iOS, перемикач має це показати.
    func refresh() async {
        guard isOn else { return }
        let settings = await UNUserNotificationCenter.current()
            .notificationSettings()
        if settings.authorizationStatus == .denied { disable() }
    }

    private func store(on: Bool) {
        isOn = on
        UserDefaults.standard.set(on, forKey: Self.onKey)
    }

    private func schedule() async {
        let content = UNMutableNotificationContent()
        content.title = "A minute for gratitude"
        content.body = "What good things happened today?"
        content.sound = .default

        var parts = DateComponents()
        parts.hour = minutes / 60
        parts.minute = minutes % 60

        // Той самий ідентифікатор замінює попереднє нагадування.
        let request = UNNotificationRequest(
            identifier: Self.notificationID,
            content: content,
            trigger: UNCalendarNotificationTrigger(
                dateMatching: parts,
                repeats: true
            )
        )
        try? await UNUserNotificationCenter.current().add(request)
    }
}
