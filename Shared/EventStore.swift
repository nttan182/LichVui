import Foundation

/// Lưu lịch vào thư mục dùng chung (App Group) để cả app lẫn widget đều đọc được.
final class EventStore {
    /// ⚠️ Đổi thành App Group của bạn (phải giống hệt trong Signing & Capabilities của cả 2 target)
    static let appGroup = "group.com.lichvui7k3q.lichvui"
    static let shared = EventStore()

    private var fileURL: URL {
        let base = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroup)
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("events.json")
    }

    func load() -> [Event] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([Event].self, from: data)) ?? []
    }

    func save(_ events: [Event]) {
        do {
            let data = try JSONEncoder().encode(events)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Không lưu được lịch: \(error)")
        }
    }
}
