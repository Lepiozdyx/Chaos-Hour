import SwiftUI
import SwiftData

struct Chaos_HourApp: View {
    var body: some View {
        TabBarView()
            .preferredColorScheme(.light)
            .modelContainer(for: [
                TicketModel.self,
            ])
    }
}
