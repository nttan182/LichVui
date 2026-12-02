import SwiftUI
import UserNotifications

@main
struct LichVuiApp: App {
    @StateObject private var vm = EventsViewModel()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // Cho phép hiện pop-up kể cả khi đang mở app
        UNUserNotificationCenter.current().delegate = NotificationManager.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
                .task {
                    await NotificationManager.shared.requestPermission()
                    vm.refreshSchedules()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { vm.reload() }
        }
    }
}
