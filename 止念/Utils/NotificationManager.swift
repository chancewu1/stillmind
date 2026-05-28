import UserNotifications
import SwiftUI
import Combine

struct ReminderTime: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var hour: Int
    var minute: Int
    var isEnabled: Bool = true

    var displayString: String {
        String(format: "%02d:%02d", hour, minute)
    }
}

@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var reminders: [ReminderTime] = []
    @Published var isAuthorized: Bool = false

    private let storageKey = "saved_reminders"

    private let messages: [String] = [
        "我知道你很忙，但5分钟呼吸练习能帮大脑重新清醒。",
        "停下来一会儿。你的大脑需要喘息的空间。",
        "此刻，放下手头的事，只是呼吸五分钟。",
        "焦虑往往活在未来，而生命只发生在当下。来练习一下？",
        "你已经够努力了。给自己五分钟的安静。",
        "念头来来去去，但你不是念头本身。呼吸，回到当下。",
        "五分钟的止念，比一小时的焦虑更有效。",
        "今天的烦恼，呼气的时候可以先放一放。"
    ]

    init() {
        loadReminders()
        checkAuthorizationStatus()
    }

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
            if granted { scheduleAll() }
            return granted
        } catch {
            return false
        }
    }

    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }

    func addReminder(hour: Int, minute: Int) {
        let reminder = ReminderTime(hour: hour, minute: minute)
        reminders.append(reminder)
        saveReminders()
        scheduleAll()
    }

    func removeReminder(at offsets: IndexSet) {
        reminders.remove(atOffsets: offsets)
        saveReminders()
        scheduleAll()
    }

    func toggleReminder(id: UUID) {
        if let index = reminders.firstIndex(where: { $0.id == id }) {
            reminders[index].isEnabled.toggle()
            saveReminders()
            scheduleAll()
        }
    }

    func scheduleAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        for reminder in reminders where reminder.isEnabled {
            schedule(reminder)
        }
    }

    private func schedule(_ reminder: ReminderTime) {
        let content = UNMutableNotificationContent()
        content.title = "止念•观心"
        content.body = messages.randomElement() ?? messages[0]
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = reminder.hour
        dateComponents.minute = reminder.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: reminder.id.uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func saveReminders() {
        if let data = try? JSONEncoder().encode(reminders) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadReminders() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([ReminderTime].self, from: data) {
            reminders = saved
        } else {
            // 默认两个提醒
            reminders = [
                ReminderTime(hour: 10, minute: 0),
                ReminderTime(hour: 21, minute: 30)
            ]
            saveReminders()
        }
    }
}
