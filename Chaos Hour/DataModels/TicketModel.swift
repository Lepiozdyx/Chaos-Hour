import Foundation
import SwiftData

@Model
class TicketModel {
    var id = UUID()
    
    var dateStart: Date
    var dateEnd: Date
    
    var ticketType: TicketType
    var weight: Weight
    var isComplete: Bool = false
    
    init(id: UUID = UUID(), dateStart: Date, dateEnd: Date, ticketType: TicketType, weight: Weight) {
        self.id = id
        self.dateStart = dateStart
        self.dateEnd = dateEnd
        self.ticketType = ticketType
        self.weight = weight
    }
}

enum TicketType: String, CaseIterable, Codable {
    case paper, plastic, glass, wild, organic
}

enum Weight: Int, CaseIterable, Codable {
    case `1` = 1
    case `3` = 3
    case `5` = 5
}
