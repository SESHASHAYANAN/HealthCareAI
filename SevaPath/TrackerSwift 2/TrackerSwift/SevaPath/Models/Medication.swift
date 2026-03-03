import Foundation
import SwiftData

@Model
class Medication {
    var id: UUID
    var name: String
    var brandName: String?
    var dosage: String
    var form: String
    var frequencyRaw: String
    var scheduleRaw: [String]
    var startDate: Date
    var endDate: Date?
    var prescribedBy: String
    var purpose: String
    var sideEffects: [String]
    var foodInteractions: [String]
    var instructions: String
    var stockCount: Int
    var refillDate: Date?
    var colorHex: String
    
    var frequency: MedicationFrequency {
        get { MedicationFrequency(rawValue: frequencyRaw) ?? .onceDaily }
        set { frequencyRaw = newValue.rawValue }
    }
    
    var schedule: [MedicationTimeSlot] {
        get { scheduleRaw.compactMap { MedicationTimeSlot(rawValue: $0) } }
        set { scheduleRaw = newValue.map { $0.rawValue } }
    }
    
    init(
        name: String,
        brandName: String? = nil,
        dosage: String,
        form: String = "Tablet",
        frequency: MedicationFrequency = .twiceDaily,
        schedule: [MedicationTimeSlot] = [.morning, .night],
        prescribedBy: String = "",
        purpose: String = "",
        sideEffects: [String] = [],
        foodInteractions: [String] = [],
        instructions: String = "",
        stockCount: Int = 30,
        colorHex: String = "#2E7D32"
    ) {
        self.id = UUID()
        self.name = name
        self.brandName = brandName
        self.dosage = dosage
        self.form = form
        self.frequencyRaw = frequency.rawValue
        self.scheduleRaw = schedule.map { $0.rawValue }
        self.startDate = Date()
        self.prescribedBy = prescribedBy
        self.purpose = purpose
        self.sideEffects = sideEffects
        self.foodInteractions = foodInteractions
        self.instructions = instructions
        self.stockCount = stockCount
        self.colorHex = colorHex
    }
    
    static var sampleMedications: [Medication] {
        [
            Medication(
                name: "Metformin",
                brandName: "Glucophage",
                dosage: "500mg",
                frequency: .twiceDaily,
                schedule: [.afterBreakfast, .afterDinner],
                prescribedBy: "Dr. Radhika Menon",
                purpose: "Controls blood sugar levels",
                sideEffects: ["Stomach upset", "Nausea"],
                foodInteractions: ["Avoid alcohol", "Take with food"],
                instructions: "Take with food to reduce stomach upset",
                colorHex: "#FF6F00"
            ),
            Medication(
                name: "Amlodipine",
                brandName: "Amlokind",
                dosage: "5mg",
                frequency: .onceDaily,
                schedule: [.afterBreakfast],
                prescribedBy: "Dr. Radhika Menon",
                purpose: "Controls blood pressure",
                sideEffects: ["Dizziness", "Swelling in ankles"],
                foodInteractions: ["Avoid grapefruit"],
                instructions: "Take with breakfast",
                colorHex: "#1976D2"
            ),
            Medication(
                name: "Atorvastatin",
                brandName: "Lipitor",
                dosage: "20mg",
                frequency: .onceDaily,
                schedule: [.night],
                prescribedBy: "Dr. Radhika Menon",
                purpose: "Controls cholesterol levels",
                sideEffects: ["Muscle pain", "Joint pain"],
                foodInteractions: ["Avoid grapefruit"],
                instructions: "Take at bedtime",
                colorHex: "#7B1FA2"
            ),
            Medication(
                name: "Vitamin D3",
                brandName: "D-Rise",
                dosage: "1000 IU",
                frequency: .onceDaily,
                schedule: [.afterLunch],
                prescribedBy: "Dr. Radhika Menon",
                purpose: "Treats Vitamin D deficiency, bone health",
                instructions: "Take after lunch with fat-containing food",
                colorHex: "#F9A825"
            ),
            Medication(
                name: "Calcium",
                brandName: "Shelcal",
                dosage: "500mg",
                frequency: .onceDaily,
                schedule: [.night],
                prescribedBy: "Dr. Radhika Menon",
                purpose: "Bone health, prevents osteoporosis",
                instructions: "Take at bedtime, not with Atorvastatin—space 2 hours apart",
                colorHex: "#E0E0E0"
            )
        ]
    }
}
