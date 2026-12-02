import WidgetKit
import SwiftUI

// MARK: - Dữ liệu cho widget

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let next: Event?
    let others: [Event]      // các lịch tiếp theo sau `next`
    let todayCount: Int

    static func make(at date: Date, events: [Event]) -> ScheduleEntry {
        let next = events.nextEvent(after: date)
        let others = events.upcoming(from: date).filter { $0.id != next?.id }
        return ScheduleEntry(date: date, next: next, others: Array(others.prefix(4)),
                             todayCount: events.on(date).count)
    }

    static var sample: ScheduleEntry { make(at: .now, events: Event.samples) }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        let events = EventStore.shared.load()
        completion(context.isPreview && events.isEmpty ? .sample : .make(at: .now, events: events))
    }

    /// Tạo một mốc cập nhật tại mỗi thời điểm lịch bắt đầu/kết thúc (trong 24h tới)
    /// và lúc nửa đêm, để widget luôn hiện đúng "lịch sắp tới".
    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let now = Date()
        let events = EventStore.shared.load()
        let horizon = now.addingTimeInterval(24 * 3600)

        var dates: Set<Date> = [now]
        for e in events where e.end > now {
            if e.start > now && e.start < horizon { dates.insert(e.start) }
            if e.end < horizon { dates.insert(e.end) }
        }
        let midnight = Calendar.current.startOfDay(for: now.addingTimeInterval(24 * 3600))
        dates.insert(midnight)

        let entries = dates.sorted().prefix(40).map { ScheduleEntry.make(at: $0, events: events) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

// MARK: - Widget

struct LichVuiWidget: Widget {
    let kind = "LichVuiWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            LichVuiWidgetView(entry: entry)
        }
        .configurationDisplayName("Lịch sắp tới")
        .description("Xem nhanh lịch sắp tới ngay trên màn hình.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,                         // Màn hình chính
            .accessoryRectangular, .accessoryCircular, .accessoryInline,       // Màn hình khoá
        ])
    }
}

struct LichVuiWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ScheduleEntry

    var body: some View {
        switch family {
        case .systemMedium:         MediumView(entry: entry)
        case .systemLarge:          LargeView(entry: entry)
        case .accessoryRectangular: LockRectView(entry: entry)
        case .accessoryCircular:    LockCircleView(entry: entry)
        case .accessoryInline:      LockInlineView(entry: entry)
        default:                    SmallView(entry: entry)
        }
    }
}

// MARK: - Thành phần chung

/// "Sau 25 phút" (tự đếm ngược) hoặc "Đang diễn ra"
private struct CountdownText: View {
    let event: Event
    let now: Date
    var body: some View {
        if event.isOngoing(at: now) {
            Text("Đang diễn ra")
        } else {
            Text("Sau \(event.start, style: .relative)")
        }
    }
}

private struct EmptyWidget: View {
    var compact = false
    var body: some View {
        VStack(spacing: 4) {
            Text("🎉").font(compact ? .title : .largeTitle)
            Text("Rảnh rang!").font(.headline).foregroundStyle(Theme.ink)
            if !compact {
                Text("Chưa có lịch sắp tới").font(.caption).foregroundStyle(Theme.subtle)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Thẻ màu nổi bật cho lịch kế tiếp
private struct NextBlock: View {
    let event: Event
    let now: Date
    var titleFont: Font = .headline

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .top) {
                Text(VN.dayLabel(event.start).uppercased())
                    .font(.caption2.bold())
                    .opacity(0.85)
                Spacer(minLength: 0)
                Text(event.emoji).font(.title2)
            }
            Spacer(minLength: 0)
            Text(event.title)
                .font(titleFont)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text(VN.timeRange(event))
                .font(.subheadline.weight(.semibold))
            CountdownText(event: event, now: now)
                .font(.caption.weight(.semibold))
                .opacity(0.9)
        }
        .foregroundStyle(event.color.onColor)
    }
}

private struct MiniRow: View {
    let event: Event
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(event.color.color)
                .frame(width: 4, height: 30)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(event.emoji) \(event.title)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(event.isAllDay ? "\(VN.dayLabel(event.start)) · Cả ngày"
                                    : "\(VN.dayLabel(event.start)) · \(VN.time(event.start))")
                    .font(.caption2)
                    .foregroundStyle(Theme.subtle)
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Màn hình chính

private struct SmallView: View {
    let entry: ScheduleEntry
    var body: some View {
        Group {
            if let e = entry.next {
                NextBlock(event: e, now: entry.date)
            } else {
                EmptyWidget(compact: true)
            }
        }
        .containerBackground(for: .widget) {
            if let e = entry.next { e.color.gradient } else { Theme.background }
        }
    }
}

private struct MediumView: View {
    let entry: ScheduleEntry
    var body: some View {
        Group {
            if let e = entry.next {
                HStack(spacing: 12) {
                    NextBlock(event: e, now: entry.date)
                        .padding(12)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(e.color.gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tiếp theo")
                            .font(.caption.bold())
                            .foregroundStyle(Theme.subtle)
                        if entry.others.isEmpty {
                            Text("Không còn lịch nào khác 🌿")
                                .font(.caption)
                                .foregroundStyle(Theme.subtle)
                        }
                        ForEach(entry.others.prefix(3)) { MiniRow(event: $0) }
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                EmptyWidget()
            }
        }
        .containerBackground(Theme.background, for: .widget)
    }
}

private struct LargeView: View {
    let entry: ScheduleEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(VN.longDay(entry.date).capitalizedFirstLetter)
                    .font(.system(.headline, design: .rounded).bold())
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(entry.todayCount) lịch hôm nay")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
            if let e = entry.next {
                NextBlock(event: e, now: entry.date, titleFont: .title3.bold())
                    .padding(14)
                    .frame(height: 130)
                    .background(e.color.gradient, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                Text("Tiếp theo")
                    .font(.caption.bold())
                    .foregroundStyle(Theme.subtle)
                ForEach(entry.others.prefix(4)) { MiniRow(event: $0) }
                Spacer(minLength: 0)
            } else {
                EmptyWidget()
            }
        }
        .containerBackground(Theme.background, for: .widget)
    }
}

// MARK: - Màn hình khoá

private struct LockRectView: View {
    let entry: ScheduleEntry
    var body: some View {
        Group {
            if let e = entry.next {
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(e.emoji) \(e.title)")
                        .font(.headline)
                        .lineLimit(1)
                        .widgetAccentable()
                    Text("\(VN.dayLabel(e.start)) · \(VN.timeRange(e))")
                        .font(.caption)
                    CountdownText(event: e, now: entry.date)
                        .font(.caption)
                        .opacity(0.8)
                }
            } else {
                Text("🎉 Không có lịch sắp tới").font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(for: .widget) { Color.clear }
    }
}

private struct LockCircleView: View {
    let entry: ScheduleEntry
    var body: some View {
        VStack(spacing: 0) {
            if let e = entry.next {
                Text(e.emoji).font(.title3)
                Text(e.isAllDay ? "Cả ngày" : VN.time(e.start))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.7)
            } else {
                Text("🎉").font(.title2)
            }
        }
        .containerBackground(for: .widget) { AccessoryWidgetBackground() }
    }
}

private struct LockInlineView: View {
    let entry: ScheduleEntry
    var body: some View {
        Group {
            if let e = entry.next {
                Text("\(e.emoji) \(e.isAllDay ? "" : VN.time(e.start) + " ")\(e.title)")
            } else {
                Text("🎉 Rảnh rang")
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

private extension String {
    var capitalizedFirstLetter: String { prefix(1).uppercased() + dropFirst() }
}

// MARK: - Xem trước trong Xcode

#Preview("Nhỏ", as: .systemSmall) { LichVuiWidget() } timeline: { ScheduleEntry.sample }
#Preview("Vừa", as: .systemMedium) { LichVuiWidget() } timeline: { ScheduleEntry.sample }
#Preview("Lớn", as: .systemLarge) { LichVuiWidget() } timeline: { ScheduleEntry.sample }
#Preview("Khoá", as: .accessoryRectangular) { LichVuiWidget() } timeline: { ScheduleEntry.sample }
