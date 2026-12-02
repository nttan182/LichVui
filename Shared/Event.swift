import Foundation

struct Event: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var note: String = ""
    var start: Date
    var end: Date
    var isAllDay: Bool = false
    var emoji: String = "📌"
    var color: EventColor = .coral
    var reminder: ReminderOption = .min15

    /// Lịch có diễn ra (dù chỉ một phần) trong ngày `day` không
    func occurs(on day: Date, calendar: Calendar = .current) -> Bool {
        let dayStart = calendar.startOfDay(for: day)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return false }
        return start < dayEnd && end > dayStart
    }

    func isOngoing(at now: Date) -> Bool { start <= now && now < end }

    /// Lịch mới mặc định cho ngày đang chọn
    static func new(on day: Date, calendar: Calendar = .current) -> Event {
        let now = Date()
        let start: Date
        if calendar.isDateInToday(day) {
            // giờ tròn kế tiếp
            let next = calendar.date(byAdding: .hour, value: 1, to: now) ?? now
            start = calendar.date(bySettingHour: calendar.component(.hour, from: next),
                                  minute: 0, second: 0, of: next) ?? next
        } else {
            start = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
        }
        return Event(title: "", start: start, end: start.addingTimeInterval(3600))
    }
}

enum ReminderOption: Int, Codable, CaseIterable, Identifiable {
    case none = -1, atTime = 0, min5 = 5, min15 = 15, min30 = 30, hour1 = 60, day1 = 1440

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .none:   "Không nhắc"
        case .atTime: "Đúng giờ"
        case .min5:   "Trước 5 phút"
        case .min15:  "Trước 15 phút"
        case .min30:  "Trước 30 phút"
        case .hour1:  "Trước 1 giờ"
        case .day1:   "Trước 1 ngày"
        }
    }
}

// MARK: - Truy vấn dùng chung cho app & widget

extension Array where Element == Event {
    /// Các lịch chưa kết thúc, xếp theo giờ bắt đầu
    func upcoming(from now: Date = .now, limit: Int = .max) -> [Event] {
        Array(filter { $0.end > now }.sorted { $0.start < $1.start }.prefix(limit))
    }

    /// Lịch "sắp tới" nổi bật nhất: ưu tiên lịch có giờ cụ thể, rồi mới tới lịch cả ngày
    func nextEvent(after now: Date = .now) -> Event? {
        let list = upcoming(from: now)
        return list.first(where: { !$0.isAllDay }) ?? list.first
    }

    func on(_ day: Date) -> [Event] {
        filter { $0.occurs(on: day) }
            .sorted { ($0.isAllDay ? 0 : 1, $0.start) < ($1.isAllDay ? 0 : 1, $1.start) }
    }
}

// MARK: - Dữ liệu mẫu (cho Preview & thư viện widget)

extension Event {
    static var samples: [Event] {
        let cal = Calendar.current
        let now = Date()
        func at(_ dayOffset: Int, _ h: Int, _ m: Int) -> Date {
            let d = cal.date(byAdding: .day, value: dayOffset, to: now) ?? now
            return cal.date(bySettingHour: h, minute: m, second: 0, of: d) ?? d
        }
        let soon = now.addingTimeInterval(25 * 60)
        return [
            Event(title: "Họp nhóm dự án", note: "Phòng 3B", start: soon,
                  end: soon.addingTimeInterval(3600), emoji: "💼", color: .sky),
            Event(title: "Tập yoga", start: at(0, 18, 30), end: at(0, 19, 30),
                  emoji: "🧘‍♀️", color: .mint),
            Event(title: "Ăn tối cùng gia đình", start: at(0, 20, 0), end: at(0, 21, 0),
                  emoji: "🍜", color: .sun),
            Event(title: "Sinh nhật Lan", start: at(1, 19, 0), end: at(1, 22, 0),
                  emoji: "🎂", color: .pink),
        ]
    }
}
