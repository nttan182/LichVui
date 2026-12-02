import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var vm: EventsViewModel
    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var editing: Event?
    @State private var newEvent: Event?
    @State private var showPicker = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Theme.background.ignoresSafeArea()

            List {
                header.plainRow()

                WeekStrip(selected: $selectedDay, hasEvents: vm.hasEvents(on:))
                    .plainRow(EdgeInsets(top: 4, leading: 0, bottom: 12, trailing: 0))

                // Thẻ "Sắp tới" tự cập nhật mỗi 30 giây
                if vm.nextEvent(after: .now) != nil {
                    TimelineView(.periodic(from: .now, by: 30)) { ctx in
                        if let next = vm.nextEvent(after: ctx.date) {
                            NextUpCard(event: next, now: ctx.date)
                                .onTapGesture { editing = next }
                        }
                    }
                    .plainRow()
                }

                Text(VN.dayLabel(selectedDay) == "Hôm nay" ? "Lịch hôm nay" : "Lịch \(VN.dayLabel(selectedDay).lowercased())")
                    .font(.title3.bold())
                    .foregroundStyle(Theme.ink)
                    .plainRow(EdgeInsets(top: 12, leading: 20, bottom: 4, trailing: 20))

                let items = vm.events(on: selectedDay)
                if items.isEmpty {
                    EmptyDayView().plainRow()
                } else {
                    ForEach(items) { event in
                        EventRow(event: event)
                            .onTapGesture { editing = event }
                            .swipeActions {
                                Button(role: .destructive) { vm.delete(event) } label: {
                                    Label("Xoá", systemImage: "trash")
                                }
                            }
                            .plainRow(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                    }
                }

                Color.clear.frame(height: 90).plainRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)

            AddButton { newEvent = .new(on: selectedDay) }
                .padding(24)
        }
        .sheet(item: $newEvent) { EventEditorView(event: $0, isNew: true).environmentObject(vm) }
        .sheet(item: $editing) { EventEditorView(event: $0, isNew: false).environmentObject(vm) }
        .sheet(isPresented: $showPicker) { datePickerSheet }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(VN.greeting())
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.subtle)
                Text(VN.longDay(.now).capitalizedFirst)
                    .font(.system(.largeTitle, design: .rounded).bold())
                    .foregroundStyle(Theme.ink)
            }
            Spacer()
            Button { showPicker = true } label: {
                Image(systemName: "calendar")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 44, height: 44)
                    .background(Theme.card, in: Circle())
                    .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var datePickerSheet: some View {
        VStack {
            DatePicker("Chọn ngày", selection: $selectedDay, in: WeekStrip.range, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .environment(\.locale, VN.locale)
                .tint(Theme.accent)
                .padding()
            Button("Về hôm nay") {
                selectedDay = Calendar.current.startOfDay(for: .now)
                showPicker = false
            }
            .font(.headline)
            .tint(Theme.accent)
        }
        .presentationDetents([.medium, .large])
        .onChange(of: selectedDay) { _, new in
            selectedDay = Calendar.current.startOfDay(for: new)
        }
    }
}

// MARK: - Dải chọn ngày

struct WeekStrip: View {
    @Binding var selected: Date
    let hasEvents: (Date) -> Bool

    static var range: ClosedRange<Date> {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return cal.date(byAdding: .day, value: -30, to: today)!...cal.date(byAdding: .day, value: 365, to: today)!
    }

    private var days: [Date] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return (-30...365).compactMap { cal.date(byAdding: .day, value: $0, to: today) }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
                    ForEach(days, id: \.self) { day in
                        DayPill(day: day,
                                isSelected: Calendar.current.isDate(day, inSameDayAs: selected),
                                hasEvents: hasEvents(day))
                            .id(day)
                            .onTapGesture {
                                withAnimation(.spring(duration: 0.3)) { selected = day }
                            }
                    }
                }
                .padding(.horizontal, 20)
            }
            .frame(height: 84)
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
            .onChange(of: selected) { _, new in
                withAnimation { proxy.scrollTo(Calendar.current.startOfDay(for: new), anchor: .center) }
            }
        }
    }
}

private struct DayPill: View {
    let day: Date
    let isSelected: Bool
    let hasEvents: Bool

    var body: some View {
        let isToday = Calendar.current.isDateInToday(day)
        VStack(spacing: 6) {
            Text(VN.weekdayShort(day))
                .font(.caption.weight(.semibold))
            Text("\(Calendar.current.component(.day, from: day))")
                .font(.system(.title3, design: .rounded).bold())
            Circle()
                .fill(hasEvents ? (isSelected ? Color.white : Theme.accent) : .clear)
                .frame(width: 6, height: 6)
        }
        .foregroundStyle(isSelected ? Color.white : Theme.ink)
        .frame(width: 52, height: 76)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isSelected ? AnyShapeStyle(Theme.accentGradient) : AnyShapeStyle(Theme.card))
        }
        .overlay {
            if isToday && !isSelected {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.accent, lineWidth: 2)
            }
        }
        .shadow(color: isSelected ? Theme.accent.opacity(0.35) : .black.opacity(0.04),
                radius: isSelected ? 8 : 4, y: 3)
    }
}

// MARK: - Thẻ "Sắp tới"

struct NextUpCard: View {
    let event: Event
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("SẮP TỚI", systemImage: "sparkles")
                    .font(.caption.bold())
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.white.opacity(0.25), in: Capsule())
                Spacer()
                Text(event.emoji).font(.system(size: 40))
            }
            Text(event.title)
                .font(.system(.title2, design: .rounded).bold())
                .lineLimit(2)
            HStack(spacing: 6) {
                Image(systemName: "clock.fill")
                Text("\(VN.dayLabel(event.start)) · \(VN.timeRange(event))")
            }
            .font(.subheadline.weight(.semibold))
            Text(VN.countdown(event, now: now))
                .font(.headline)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(.white.opacity(0.3), in: Capsule())
        }
        .foregroundStyle(event.color.onColor)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(event.color.gradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: event.color.color.opacity(0.35), radius: 14, y: 8)
        .padding(.horizontal, 20)
    }
}

// MARK: - Một dòng lịch

struct EventRow: View {
    let event: Event

    var body: some View {
        let isPast = event.end < .now
        HStack(spacing: 14) {
            Text(event.emoji)
                .font(.title2)
                .frame(width: 50, height: 50)
                .background(event.color.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .strikethrough(isPast)
                Text(VN.timeRange(event))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(event.color.color)
                if !event.note.isEmpty {
                    Text(event.note)
                        .font(.footnote)
                        .foregroundStyle(Theme.subtle)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if event.reminder != .none {
                Image(systemName: "bell.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.subtle.opacity(0.6))
            }
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        .opacity(isPast ? 0.5 : 1)
        .contentShape(Rectangle())
    }
}

struct EmptyDayView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("🌈").font(.system(size: 48))
            Text("Ngày này còn trống trơn")
                .font(.headline).foregroundStyle(Theme.ink)
            Text("Bấm nút + để thêm lịch nhé")
                .font(.subheadline).foregroundStyle(Theme.subtle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
    }
}

struct AddButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(Theme.accentGradient, in: Circle())
                .shadow(color: Theme.accent.opacity(0.45), radius: 12, y: 6)
        }
        .accessibilityLabel("Thêm lịch")
    }
}

// MARK: - Helpers

extension View {
    func plainRow(_ insets: EdgeInsets = EdgeInsets()) -> some View {
        self.listRowInsets(insets)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}

extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

#Preview {
    ContentView().environmentObject(EventsViewModel())
}
