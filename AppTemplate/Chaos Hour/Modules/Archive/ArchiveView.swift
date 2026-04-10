import SwiftUI
import SwiftData

struct ArchiveView: View {
    @Query private var tickets: [TicketModel]
    
    @State private var selectedPeriod: Period = .weekly
    
    enum Period: String, CaseIterable {
        case weekly = "Weekly"
        case monthly = "Monthly"
    }
    
    private var completedTickets: [TicketModel] {
        tickets.filter { $0.isComplete }
    }
    
    // FIX: фильтрация по dateStart, а не по dateEnd<=now
    private var filteredTickets: [TicketModel] {
        let calendar = Calendar.current
        let now = Date()
        
        let startDate: Date
        switch selectedPeriod {
        case .weekly:
            startDate = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .monthly:
            startDate = calendar.date(byAdding: .month, value: -1, to: now) ?? now
        }
        
        return completedTickets
            .filter { $0.dateStart >= startDate && $0.dateStart <= now }
            .sorted { $0.dateStart > $1.dateStart }
    }
    
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: Date())
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("Eco-Archive")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 8)
                
                periodPicker
                
                HStack {
                    Text("ACTIVITY LOG")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Text(monthTitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                .padding(.top, 2)
                
                VStack(spacing: 8) {
                    if filteredTickets.isEmpty {
                        Text("No completed tickets for this period.")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                    } else {
                        ForEach(filteredTickets, id: \.id) { ticket in
                            archiveRow(ticket: ticket)
                        }
                    }
                }
                
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .background(Color(white: 0.95))
    }
    
    private var periodPicker: some View {
        HStack(spacing: 4) {
            periodButton(.weekly)
            periodButton(.monthly)
        }
        .padding(4)
        .background(Color.black.opacity(0.08))
        .clipShape(Capsule())
    }
    
    private func periodButton(_ period: Period) -> some View {
        Button {
            selectedPeriod = period
        } label: {
            Text(period.rawValue)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(
                    selectedPeriod == period ? AnyView(Capsule().fill(Color.white)) : AnyView(Capsule().fill(Color.clear))
                )
        }
    }
    
    private func archiveRow(ticket: TicketModel) -> some View {
        HStack(spacing: 8) {
            Image(systemName: iconName(for: ticket.ticketType))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(iconColor(for: ticket.ticketType))
                .frame(width: 20)
            
            Text(rowDateString(ticket.dateStart))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)
            
            Text("|")
                .font(.system(size: 12))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(capitalized(ticket.ticketType.rawValue))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.black)
            
            Text("|")
                .font(.system(size: 12))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("\(ticket.weight.rawValue) kg")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.black)
            
            Spacer()
            
            Text("+\(hoursDelta(for: ticket))h")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.purple)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .background(Color.black.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func hoursDelta(for ticket: TicketModel) -> Int {
        let sec = max(0, Int(ticket.dateEnd.timeIntervalSince(ticket.dateStart)))
        return max(1, sec / 3600)
    }
    
    private func rowDateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private func capitalized(_ value: String) -> String {
        value.prefix(1).uppercased() + value.dropFirst()
    }
    
    private func iconName(for type: TicketType) -> String {
        switch type {
        case .paper: return "doc.fill"
        case .plastic: return "figure.wave"
        case .glass: return "wineglass"
        case .wild: return "flame.fill"
        case .organic: return "leaf.fill"
        }
    }
    
    private func iconColor(for type: TicketType) -> Color {
        switch type {
        case .paper: return .pink
        case .plastic: return .cyan
        case .glass: return .indigo
        case .wild: return .orange
        case .organic: return .green
        }
    }
}

#Preview {
    ArchiveView()
        .modelContainer(for: TicketModel.self, inMemory: true)
}
