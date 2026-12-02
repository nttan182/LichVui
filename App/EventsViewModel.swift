import SwiftUI
import WidgetKit

@MainActor
final class EventsViewModel: ObservableObject {
    @Published private(set) var events: [Event] = []

    init() { events = EventStore.shared.load() }

    func reload() {
        events = EventStore.shared.load()
        refreshSchedules()
    }

    func events(on day: Date) -> [Event] { events.on(day) }
    func hasEvents(on day: Date) -> Bool { events.contains { $0.occurs(on: day) } }
    func nextEvent(after now: Date) -> Event? { events.nextEvent(after: now) }

    func upsert(_ event: Event) {
        if let i = events.firstIndex(where: { $0.id == event.id }) {
            events[i] = event
        } else {
            events.append(event)
        }
        persist()
    }

    func delete(_ event: Event) {
        events.removeAll { $0.id == event.id }
        persist()
    }

    private func persist() {
        EventStore.shared.save(events)
        refreshSchedules()
    }

    /// Đặt lại thông báo + làm mới widget
    func refreshSchedules() {
        NotificationManager.shared.rescheduleAll(events)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
