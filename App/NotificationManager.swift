import Foundation
import UserNotifications

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    func requestPermission() async {
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// iOS chỉ giữ tối đa 64 thông báo chờ, nên mỗi lần thay đổi ta xoá hết
    /// rồi đặt lại cho ~60 lịch gần nhất.
    func rescheduleAll(_ events: [Event]) {
        center.removeAllPendingNotificationRequests()
        let now = Date()
        let items = events
            .compactMap { e -> (Event, Date)? in
                guard let fire = fireDate(for: e), fire > now else { return nil }
                return (e, fire)
            }
            .sorted { $0.1 < $1.1 }
            .prefix(60)

        for (event, fire) in items {
            let content = UNMutableNotificationContent()
            content.title = "\(event.emoji) \(event.title)"
            content.body = body(for: event)
            content.sound = .default
            content.threadIdentifier = "lichvui"

            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            center.add(UNNotificationRequest(identifier: event.id.uuidString,
                                             content: content, trigger: trigger))
        }
    }

    private func fireDate(for e: Event) -> Date? {
        guard e.reminder != .none else { return nil }
        // Lịch cả ngày: nhắc lúc 8:00 sáng
        let base = e.isAllDay
            ? Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: e.start) ?? e.start
            : e.start
        return base.addingTimeInterval(-Double(e.reminder.rawValue) * 60)
    }

    private func body(for e: Event) -> String {
        let when = e.isAllDay ? "Cả ngày \(VN.dayLabel(e.start).lowercased())"
                              : "Bắt đầu lúc \(VN.time(e.start))"
        let lead: String = switch e.reminder {
        case .atTime: " — ngay bây giờ!"
        case .day1:   " — ngày mai nhé"
        case .none:   ""
        default:      " (còn \(e.reminder.rawValue >= 60 ? "\(e.reminder.rawValue / 60) giờ" : "\(e.reminder.rawValue) phút"))"
        }
        let note = e.note.isEmpty ? "" : "\n\(e.note)"
        return when + lead + note
    }

    // Hiện banner kể cả khi app đang mở
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
