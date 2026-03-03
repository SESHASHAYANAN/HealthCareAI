import Foundation
import SwiftData

@Model
class Dose {
    var id: UUID
    var medicationName: String
    var scheduledTime: Date
    var takenTime: Date?
    var statusRaw: String
    var methodRaw: String
    var notes: String?
    
    var status: DoseStatus {
        get { DoseStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }
    
    var method: LogMethod {
        get { LogMethod(rawValue: methodRaw) ?? .manual }
        set { methodRaw = newValue.rawValue }
    }
    
    var isOverdue: Bool {
        status == .pending && scheduledTime < Date()
    }
    
    init(
        medicationName: String,
        scheduledTime: Date,
        status: DoseStatus = .pending,
        method: LogMethod = .manual
    ) {
        self.id = UUID()
        self.medicationName = medicationName
        self.scheduledTime = scheduledTime
        self.statusRaw = status.rawValue
        self.methodRaw = method.rawValue
    }
    
    func markAsTaken() {
        self.status = .taken
        self.takenTime = Date()
    }
    
    func markAsMissed() {
        self.status = .missed
    }
    
    static func sampleDoses() -> [Dose] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return [
            {
                let d = Dose(
                    medicationName: "Metformin",
                    scheduledTime: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!,
                    status: .taken,
                    method: .voice
                )
                d.takenTime = calendar.date(bySettingHour: 9, minute: 15, second: 0, of: today)
                return d
            }(),
            Dose(
                medicationName: "Amlodipine",
                scheduledTime: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!,
                status: .taken,
                method: .manual
            ),
            Dose(
                medicationName: "Vitamin D3",
                scheduledTime: calendar.date(bySettingHour: 14, minute: 0, second: 0, of: today)!,
                status: .pending
            ),
            Dose(
                medicationName: "Metformin",
                scheduledTime: calendar.date(bySettingHour: 21, minute: 0, second: 0, of: today)!,
                status: .pending
            ),
            Dose(
                medicationName: "Atorvastatin",
                scheduledTime: calendar.date(bySettingHour: 21, minute: 30, second: 0, of: today)!,
                status: .pending
            ),
            Dose(
                medicationName: "Calcium",
                scheduledTime: calendar.date(bySettingHour: 22, minute: 0, second: 0, of: today)!,
                status: .pending
            )
        ]
    }
}
