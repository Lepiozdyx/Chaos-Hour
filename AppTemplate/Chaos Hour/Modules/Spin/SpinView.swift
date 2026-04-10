import SwiftUI
import SwiftData

struct SpinView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tickets: [TicketModel]
    
    @State private var rotation: Double = 0
    @State private var isSpinning = false
    @State private var selectedWeight: String = "3 kg"
    @State private var showResult = false
    @State private var resultText = ""
    @State private var selectedSegmentName: String = "Plastic"
    
    @State private var showTicketOverlay = false
    @State private var ticketHours = 13
    @State private var ticketMinutes = 42
    @State private var ticketSeconds = 0
    
    @State private var currentTicketEndDate: Date?
    @State private var countdownTimer: Timer?
    
    init() {
        let `1` = 315
        let `2` = 45
        let `3` = 135
        let `4` = 175
        let `5` = 220
        
        self.wheelSegments = [
            (name: .glass, minAngle: `1`, maxAngle: `2`),
            (name: .paper, minAngle: `2`, maxAngle: `3`),
            (name: .wild, minAngle: `3`, maxAngle: `4`),
            (name: .organic, minAngle: `4`, maxAngle: `5`),
            (name: .plastic, minAngle: `5`, maxAngle: `1`),
        ]
    }
    
    let wheelSegments: [(name: TicketType, minAngle: Int, maxAngle: Int)]
    
    let segmentColors = [
        "Plastic": Color(red: 0.0, green: 0.9, blue: 1.0),
        "Glass": Color(red: 0.0, green: 0.2, blue: 0.8),
        "Paper": Color(red: 1.0, green: 0.2, blue: 0.6),
        "Organic": Color(red: 0.5, green: 0.9, blue: 1.0),
        "Wild": Color(red: 1.0, green: 0.5, blue: 0.2)
    ]
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Text("Digital Silence")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text("Recycle & Win")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("Match materials to earn bonus credits")
                            .font(.headline)
                            .foregroundColor(.black)
                        
                        Text("(To scroll the wheel, press the arrows)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 0) {
                        ZStack {
                            Image("spinMain")
                                .resizable()
                                .scaledToFit()
                                .rotationEffect(.degrees(rotation))
                                .frame(height: 380.fitH)
                            
                            VStack {
                                Spacer(minLength: 25.fitH)
                                
                                Image("spinArrow")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 70.fitH)
                                
                                Spacer(minLength: 190.fitH)
                                
                                Image("spinBase")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 70.fitH)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    Spacer()
                    
                    VStack(spacing: 12) {
                        Text("SELECT DECLARATION WEIGHT")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                        
                        HStack(spacing: 12) {
                            WeightButton(
                                title: "1 kg",
                                subtitle: "lite",
                                isSelected: selectedWeight == "1 kg"
                            ) {
                                selectedWeight = "1 kg"
                            }
                            
                            WeightButton(
                                title: "3 kg",
                                subtitle: "med",
                                isSelected: selectedWeight == "3 kg"
                            ) {
                                selectedWeight = "3 kg"
                            }
                            
                            WeightButton(
                                title: "5 kg",
                                subtitle: "heavy",
                                isSelected: selectedWeight == "5 kg"
                            ) {
                                selectedWeight = "5 kg"
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    Button(action: spinWheel) {
                        Text("SPIN & DECLARE")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(Color(red: 0.7, green: 0.3, blue: 0.6))
                            .cornerRadius(24)
                    }
                    .disabled(isSpinning)
                    .opacity(isSpinning ? 0.6 : 1)
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .disabled(showTicketOverlay)
            .blur(radius: showTicketOverlay ? 3 : 0)
            
            if showTicketOverlay {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                
                ticketOverlayView
                    .padding(.horizontal, 24)
                    .padding(60)
                    .transition(.opacity.combined(with: .scale))
                    .zIndex(10)
            }
        }
        .alert("Notice", isPresented: $showResult) {
            Button("OK") { }
        } message: {
            Text(resultText)
        }
    }
    
    private var ticketOverlayView: some View {
        ZStack {
            Image("ticketAsset")
                .resizable()
                .scaledToFit()
            
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 60)
                
                Text("\(selectedSegmentName)\nWaste")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text(selectedWeight)
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.white.opacity(0.45))
                    .padding(.top, 8)
                
                Text("TICKET EXPIRES IN")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 42)
                
                HStack(spacing: 10) {
                    timeBox(value: ticketHours)
                    Text(":").font(.system(size: 50, weight: .bold)).foregroundColor(.white)
                    timeBox(value: ticketMinutes)
                    Text(":").font(.system(size: 50, weight: .bold)).foregroundColor(.white)
                    timeBox(value: ticketSeconds)
                }
                .padding(.top, 16)
                
                HStack(spacing: 56) {
                    Text("hours")
                    Text("min")
                    Text("sec")
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
                .padding(.leading, 22)
                .padding(.top, 8)
                
                Spacer()
                
                Button {
                    stopCountdown()
                    showTicketOverlay = false
                } label: {
                    Text("HOME")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.white.opacity(0.95))
                        .clipShape(Capsule())
                }
                .padding(.bottom, 58)
            }
            .padding(.horizontal, 52)
            .padding()
        }
        .padding()
    }
    
    private func timeBox(value: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(Color(red: 1.0, green: 0.25, blue: 0.35))
                .frame(width: 92, height: 96)
            
            Text(String(format: "%02d", value))
                .font(.system(size: 56, weight: .bold))
                .foregroundColor(.white)
        }
    }
    
    private func createTicket(ticketType: TicketType) -> Date {
        let start = Date()
        let end = start.addingTimeInterval(12 * 60 * 60)
        
        let weightModel: Weight
        switch selectedWeight {
        case "1 kg":
            weightModel = .`1`
        case "5 kg":
            weightModel = .`5`
        default:
            weightModel = .`3`
        }
        
        let ticket = TicketModel(
            dateStart: start,
            dateEnd: end,
            ticketType: ticketType,
            weight: weightModel
        )
        
        ticket.isComplete = false
        
        modelContext.insert(ticket)
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to save TicketModel: \(error.localizedDescription)")
        }
        
        return end
    }
    
    private func spinWheel() {
        let descriptor = FetchDescriptor<TicketModel>(
            predicate: #Predicate { !$0.isComplete }
        )
        
        let activeTicketsCount = (try? modelContext.fetch(descriptor).count) ?? 0
        if activeTicketsCount >= 3 {
            resultText = "You have unfinished tickets. Please complete them before spinning again."
            showResult = true
            return
        }
        
        isSpinning = true
        
        let randomSpin = Double.random(in: 720...1440) + Double.random(in: 0...360)
        
        withAnimation(.easeOut(duration: 4)) {
            rotation += randomSpin
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            isSpinning = false
            determineResult()
        }
    }
    
    private func determineResult() {
        let normalizedRotation = ((rotation.truncatingRemainder(dividingBy: 360)) + 360)
            .truncatingRemainder(dividingBy: 360)
        
        let pointerAngle = (270 - Int(normalizedRotation) + 360) % 360
        
        for segment in wheelSegments {
            let minA = segment.minAngle % 360
            let maxA = segment.maxAngle % 360
            
            let isInSegment: Bool
            if minA < maxA {
                isInSegment = pointerAngle >= minA && pointerAngle < maxA
            } else {
                isInSegment = pointerAngle >= minA || pointerAngle < maxA
            }
            
            if isInSegment {
                selectedSegmentName = segment.name.rawValue
                resultText = "You got: \(segment.name.rawValue) (\(selectedWeight))"
                
                let endDate = createTicket(ticketType: segment.name)
                currentTicketEndDate = endDate
                updateCountdown()
                startCountdown()
                
                showTicketOverlay = true
                return
            }
        }
        
        selectedSegmentName = "Unknown"
        resultText = "Could not determine segment (\(selectedWeight))"
        showTicketOverlay = true
    }
    
    private func startCountdown() {
        stopCountdown()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            updateCountdown()
        }
    }
    
    private func stopCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
    
    private func updateCountdown() {
        guard let end = currentTicketEndDate else {
            ticketHours = 0
            ticketMinutes = 0
            ticketSeconds = 0
            return
        }
        
        let remaining = max(0, Int(end.timeIntervalSinceNow))
        
        ticketHours = remaining / 3600
        ticketMinutes = (remaining % 3600) / 60
        ticketSeconds = remaining % 60
        
        if remaining == 0 {
            stopCountdown()
        }
    }
}

struct WeightButton: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isSelected ? .white : .black)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .gray)
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(isSelected ? Color(red: 0.7, green: 0.3, blue: 0.6) : Color(white: 0.93))
            .cornerRadius(16)
        }
    }
}

#Preview {
    SpinView()
}
