import Foundation

/// Định dạng ngày giờ kiểu Việt Nam
enum VN {
    static let locale = Locale(identifier: "vi_VN")

    static func format(_ date: Date, _ pattern: String) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = pattern
        return f.string(from: date)
    }

    static func time(_ d: Date) -> String { format(d, "HH:mm") }

    /// "Thứ Tư, 2 tháng 12"
    static func longDay(_ d: Date) -> String { format(d, "EEEE, d 'tháng' M") }

    /// "T2" ... "T7", "CN"
    static func weekdayShort(_ d: Date, calendar: Calendar = .current) -> String {
        let w = calendar.component(.weekday, from: d)   // 1 = Chủ nhật
        return w == 1 ? "CN" : "T\(w)"
    }

    /// "Hôm nay", "Ngày mai", "Hôm qua" hoặc "T6, 04/12"
    static func dayLabel(_ d: Date, calendar: Calendar = .current) -> String {
        if calendar.isDateInToday(d) { return "Hôm nay" }
        if calendar.isDateInTomorrow(d) { return "Ngày mai" }
        if calendar.isDateInYesterday(d) { return "Hôm qua" }
        return "\(weekdayShort(d)), \(format(d, "dd/MM"))"
    }

    static func timeRange(_ e: Event) -> String {
        e.isAllDay ? "Cả ngày" : "\(time(e.start)) – \(time(e.end))"
    }

    /// "Còn 25 phút", "Còn 2 giờ 10 phút", "Đang diễn ra"...
    static func countdown(_ e: Event, now: Date = .now) -> String {
        if e.isOngoing(at: now) { return "Đang diễn ra" }
        if e.end <= now { return "Đã xong" }
        let mins = Int(e.start.timeIntervalSince(now) / 60)
        if mins < 1 { return "Sắp bắt đầu" }
        if mins < 60 { return "Còn \(mins) phút" }
        let hours = mins / 60, rest = mins % 60
        if hours < 24 { return rest == 0 ? "Còn \(hours) giờ" : "Còn \(hours) giờ \(rest) phút" }
        return "Còn \(hours / 24) ngày"
    }

    static func greeting(_ now: Date = .now) -> String {
        switch Calendar.current.component(.hour, from: now) {
        case 5..<11:  "Chào buổi sáng ☀️"
        case 11..<13: "Buổi trưa vui vẻ 🍱"
        case 13..<18: "Chào buổi chiều 🌤️"
        case 18..<23: "Buổi tối an lành 🌙"
        default:      "Khuya rồi, nghỉ ngơi nhé 💤"
        }
    }
}
