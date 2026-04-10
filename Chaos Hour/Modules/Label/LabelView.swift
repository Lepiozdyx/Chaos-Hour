import SwiftUI
import SwiftData

struct LabelView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tickets: [TicketModel]
    
    private var activeTickets: [TicketModel] {
        tickets.filter { !$0.isComplete }
    }
    
    private var pendingCount: Int {
        activeTickets.count
    }
    
    private var earliestStart: Date? {
        activeTickets.map(\.dateStart).min()
    }
    
    private var latestEnd: Date? {
        activeTickets.map(\.dateEnd).max()
    }
    
    private var elapsedProgress: Double {
        guard let start = earliestStart, let end = latestEnd else { return 0 }
        let total = end.timeIntervalSince(start)
        guard total > 0 else { return 1 }
        let elapsed = Date().timeIntervalSince(start)
        return min(max(elapsed / total, 0), 1)
    }
    
    // 1.0 = full time remains, 0.0 = time is over
    private var remainingProgress: Double {
        1 - elapsedProgress
    }
    
    private var remainingText: String {
        guard !activeTickets.isEmpty, let end = latestEnd else { return "—" }
        let seconds = max(0, Int(end.timeIntervalSinceNow))
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        return "\(h)h \(m)m"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text("Digital Silence")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 10)
                
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("INTEGRITY LEVEL")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                        Text("Silence Scale")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("WINDOW CLOSES")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                        Text(remainingText)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
                
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        // По умолчанию — белая полоска
                        Capsule()
                            .fill(Color.white)
                            .frame(height: 18)
                        
                        // Градиент только если есть невыполненные тикеты
                        if !activeTickets.isEmpty {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.red, .orange, .yellow, .green],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: max(0, remainingProgress * proxy.size.width),
                                    height: 18
                                )
                        }
                    }
                    .overlay(
                        Capsule()
                            .stroke(Color.black.opacity(0.08), lineWidth: 1)
                    )
                }
                .frame(height: 18)
                
                HStack {
                    Text("critical")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    Spacer()
                    Text("optimized")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                statusCircle
                
                HStack {
                    Text("ACTIVE DECLARATIONS")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Text("\(pendingCount) PENDING")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.08))
                        .clipShape(Capsule())
                }
                .padding(.top, 2)
                
                VStack(spacing: 10) {
                    if activeTickets.isEmpty {
                        Text("No active declarations yet.")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                    } else {
                        ForEach(activeTickets, id: \.id) { ticket in
                            ticketRow(ticket: ticket)
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 16)
        }
        .background(Color(white: 0.95))
    }
    
    private var statusCircle: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.88, green: 0.97, blue: 0.91))
                .overlay(
                    Circle()
                        .stroke(activeTickets.isEmpty ? Color.gray.opacity(0.5) : Color.green, lineWidth: 5)
                )
                .shadow(color: (activeTickets.isEmpty ? Color.clear : Color.green.opacity(0.35)), radius: 10)
                .frame(width: 205, height: 205)
            
            if activeTickets.isEmpty {
                VStack(spacing: 7) {
                    Image(systemName: "tray")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.gray)
                    Text("NO ACTIVE\nDECLARATIONS")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.gray)
                    Text("Create a ticket to start")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray.opacity(0.9))
                }
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "trash")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.green)
                    Text("DECLARE WASTE")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.green)
                    Text("PROTOCOL 8.4 ACTIVE")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.vertical, 6)
    }
    
    private func ticketRow(ticket: TicketModel) -> some View {
        HStack(spacing: 11) {
            ZStack {
                Circle()
                    .fill(Color.purple)
                    .frame(width: 44, height: 44)
                Image(systemName: "checkmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Batch #\(ticket.id.uuidString.prefix(6))-\(ticket.ticketType.rawValue.uppercased())")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.black)
                
                Text("Confirmation available")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.purple)
            }
            
            Spacer()
            
            Button {
                verify(ticket: ticket)
            } label: {
                Text("VERIFY")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color.purple)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .background(Color.white.opacity(0.6))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.purple, lineWidth: 1.2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private func verify(ticket: TicketModel) {
        ticket.isComplete = true
        do {
            try modelContext.save()
        } catch {
            print("Failed to verify ticket: \(error.localizedDescription)")
        }
    }
}

#Preview {
    LabelView()
        .modelContainer(for: TicketModel.self, inMemory: true)
}
