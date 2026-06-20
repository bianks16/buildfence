import Foundation
import UserNotifications
import Combine

// MARK: - Local reminder model

struct Reminder: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var typeRaw: String = ReminderType.concreteCured.rawValue
    var fireDate: Date = Date().addingTimeInterval(3600)
    var repeatRaw: String = RepeatInterval.none.rawValue
    var runTitle: String = ""
    var enabled: Bool = true

    var type: ReminderType { ReminderType(rawValue: typeRaw) ?? .concreteCured }
    var repeatInterval: RepeatInterval { RepeatInterval(rawValue: repeatRaw) ?? .none }
}

// MARK: - UNUserNotificationCenter wrapper (real scheduling)

final class ReminderManager: ObservableObject {

    @Published var reminders: [Reminder] { didSet { persist() } }
    @Published var authorized: Bool = false

    private let center = UNUserNotificationCenter.current()

    init() {
        self.reminders = Persistence.load([Reminder].self, key: StoreKeys.reminders) ?? []
        refreshAuthStatus()
    }

    private func persist() {
        Persistence.save(reminders, key: StoreKeys.reminders)
    }

    func refreshAuthStatus() {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorized = settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional
            }
        }
    }

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.authorized = granted
                completion?(granted)
            }
        }
    }

    // MARK: CRUD + scheduling

    func add(_ reminder: Reminder) {
        reminders.append(reminder)
        schedule(reminder)
    }

    func remove(_ reminder: Reminder) {
        center.removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
        reminders.removeAll { $0.id == reminder.id }
    }

    func remove(at offsets: IndexSet) {
        let ids = offsets.map { reminders[$0].id.uuidString }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        reminders.remove(atOffsets: offsets)
    }

    func toggle(_ reminder: Reminder) {
        guard let idx = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        reminders[idx].enabled.toggle()
        if reminders[idx].enabled { schedule(reminders[idx]) }
        else { center.removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString]) }
    }

    func clearAll() {
        center.removeAllPendingNotificationRequests()
        reminders.removeAll()
    }

    private func schedule(_ reminder: Reminder) {
        guard reminder.enabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Build Fence"
        content.body = reminder.runTitle.isEmpty
            ? reminder.type.rawValue
            : "\(reminder.type.rawValue) — \(reminder.runTitle)"
        content.sound = .default

        let trigger: UNNotificationTrigger
        switch reminder.repeatInterval {
        case .none:
            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.fireDate)
            trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        case .daily:
            let comps = Calendar.current.dateComponents([.hour, .minute], from: reminder.fireDate)
            trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        case .weekly:
            let comps = Calendar.current.dateComponents([.weekday, .hour, .minute], from: reminder.fireDate)
            trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        }

        let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
        center.add(request, withCompletionHandler: nil)

        if !authorized { requestAuthorization() }
    }

    /// Re-schedule everything (used after toggling auth on).
    func rescheduleAll() {
        center.removeAllPendingNotificationRequests()
        for r in reminders where r.enabled { schedule(r) }
    }
}
