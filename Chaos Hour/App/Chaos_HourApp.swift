import SwiftUI
import SwiftData

@main
struct Chaos_HourApp: App {
    var body: some Scene {
        WindowGroup {
            TabBarView()
                .preferredColorScheme(.light)
        }
        .modelContainer(for: [
            TicketModel.self,
        ])
    }
}
