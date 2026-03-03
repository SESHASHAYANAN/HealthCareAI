import Foundation
import SwiftData

@Model
class HydrationEntry {
    var id: UUID
    var timestamp: Date
    var amountML: Double
    var containerTypeRaw: String
    var methodRaw: String
    
    var containerType: ContainerType {
        get { ContainerType(rawValue: containerTypeRaw) ?? .mediumGlass }
        set { containerTypeRaw = newValue.rawValue }
    }
    
    var method: LogMethod {
        get { LogMethod(rawValue: methodRaw) ?? .manual }
        set { methodRaw = newValue.rawValue }
    }
    
    var amountLiters: Double {
        amountML / 1000.0
    }
    
    init(
        amountML: Double,
        containerType: ContainerType = .mediumGlass,
        method: LogMethod = .manual,
        timestamp: Date = Date()
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.amountML = amountML
        self.containerTypeRaw = containerType.rawValue
        self.methodRaw = method.rawValue
    }
    
    /// Generates realistic daily hydration entries based on current time
    /// Elderly woman target: 2000ml/day, drinks ~250ml every 2-3 hours
    static func sampleEntries() -> [HydrationEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let hour = calendar.component(.hour, from: Date())
        
        // Drinking schedule for elderly: small amounts throughout the day
        let schedule: [(hr: Int, min: Int, ml: ClosedRange<Double>, container: ContainerType)] = [
            (9, 0, 200...300, .mediumGlass),
            (11, 15, 200...280, .mediumGlass),
            (13, 0, 400...550, .waterBottle500),
            (15, 30, 200...280, .mediumGlass),
            (18, 0, 200...300, .mediumGlass),
            (20, 30, 150...250, .mediumGlass)
        ]
        
        // Fixed amounts (middle of each range) for deterministic sample data
        let fixedAmounts: [Double] = [250, 240, 475, 240, 250, 200]
        
        return schedule.enumerated().compactMap { index, entry in
            guard hour >= entry.hr else { return nil }
            return HydrationEntry(
                amountML: fixedAmounts[index],
                containerType: entry.container,
                timestamp: calendar.date(bySettingHour: entry.hr, minute: entry.min, second: 0, of: today)!
            )
        }
    }
}
