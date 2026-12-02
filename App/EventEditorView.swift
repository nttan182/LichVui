import SwiftUI

struct EventEditorView: View {
    @EnvironmentObject private var vm: EventsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Event
    @FocusState private var titleFocused: Bool
    let isNew: Bool

    static let emojis = ["📌", "💼", "📚", "🏃‍♀️", "🧘‍♀️", "🍜", "☕️", "🎂", "✈️",
                         "🩺", "🛒", "🎮", "🎵", "💡", "👨‍👩‍👧", "💖", "🎉", "🧹"]

    init(event: Event, isNew: Bool) {
        _draft = State(initialValue: event)
        self.isNew = isNew
    }

    private var dateComponents: DatePickerComponents {
        draft.isAllDay ? [.date] : [.date, .hourAndMinute]
    }

    private var canSave: Bool {
        !draft.title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        Text(draft.emoji)
                            .font(.system(size: 34))
                            .frame(width: 56, height: 56)
                            .background(draft.color.soft, in: RoundedRectangle(cornerRadius: 16))
                        TextField("Tên lịch (vd: Họp nhóm)", text: $draft.title)
                            .font(.title3.weight(.semibold))
                            .focused($titleFocused)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Self.emojis, id: \.self) { e in
                                Text(e)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle().fill(draft.emoji == e ? draft.color.soft : Color.clear)
                                    )
                                    .onTapGesture { draft.emoji = e }
                            }
                        }
                    }
                }

                Section("Màu sắc") {
                    HStack {
                        ForEach(EventColor.allCases) { c in
                            Circle()
                                .fill(c.gradient)
                                .frame(width: 34, height: 34)
                                .overlay {
                                    if draft.color == c {
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(c.onColor)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .onTapGesture { withAnimation { draft.color = c } }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Thời gian") {
                    Toggle("Cả ngày", isOn: $draft.isAllDay)
                    DatePicker("Bắt đầu", selection: $draft.start, displayedComponents: dateComponents)
                    DatePicker("Kết thúc", selection: $draft.end, in: draft.start..., displayedComponents: dateComponents)
                }

                Section("Nhắc nhở") {
                    Picker("Báo trước", selection: $draft.reminder) {
                        ForEach(ReminderOption.allCases) { Text($0.label).tag($0) }
                    }
                }

                Section("Ghi chú") {
                    TextField("Địa điểm, việc cần mang theo…", text: $draft.note, axis: .vertical)
                        .lineLimit(2...6)
                }

                if !isNew {
                    Section {
                        Button(role: .destructive) {
                            vm.delete(draft)
                            dismiss()
                        } label: {
                            Label("Xoá lịch này", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .environment(\.locale, VN.locale)
            .navigationTitle(isNew ? "Lịch mới ✨" : "Sửa lịch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") { save() }
                        .bold()
                        .disabled(!canSave)
                }
            }
            // Đổi giờ bắt đầu thì giờ kết thúc dời theo, giữ nguyên thời lượng
            .onChange(of: draft.start) { old, new in
                let duration = max(draft.end.timeIntervalSince(old), 0)
                draft.end = new.addingTimeInterval(duration)
            }
            .onAppear { if isNew { titleFocused = true } }
        }
        .tint(draft.color.color)
    }

    private func save() {
        var e = draft
        e.title = e.title.trimmingCharacters(in: .whitespaces)
        if e.isAllDay {
            let cal = Calendar.current
            e.start = cal.startOfDay(for: e.start)
            let endDay = cal.startOfDay(for: max(e.end, e.start))
            e.end = cal.date(byAdding: .day, value: 1, to: endDay)!.addingTimeInterval(-1)
        }
        vm.upsert(e)
        dismiss()
    }
}
