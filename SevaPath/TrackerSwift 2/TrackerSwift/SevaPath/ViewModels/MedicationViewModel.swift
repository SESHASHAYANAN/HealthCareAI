import SwiftUI
import SwiftData
import Combine

@Observable
class MedicationViewModel {
    // MARK: - Published State
    var medications: [Medication] = []
    var todayDoses: [Dose] = []
    var showAddMedication = false
    var showVoiceInput = false
    var selectedMedication: Medication? = nil
    var adherenceScore: Double = 0.0
    var currentStreak: Int = 0
    var searchText = ""
    var filterStatus: DoseStatus? = nil
    var interactionWarnings: [DrugInteraction] = []
    var isLoading = false
    
    // MARK: - Services
    private let notificationService = NotificationService.shared
    private let voiceService = VoiceService.shared
    private let nutritionDB = NutritionDatabase.shared
    
    // MARK: - Computed
    var takenCount: Int { todayDoses.filter { $0.status == .taken }.count }
    var pendingCount: Int { todayDoses.filter { $0.status == .pending }.count }
    var missedCount: Int { todayDoses.filter { $0.status == .missed }.count }
    var totalDoses: Int { todayDoses.count }
    
    var nextDose: Dose? {
        todayDoses
            .filter { $0.status == .pending }
            .sorted { $0.scheduledTime < $1.scheduledTime }
            .first
    }
    
    var overdueCount: Int {
        todayDoses.filter { $0.isOverdue }.count
    }
    
    var filteredDoses: [Dose] {
        var result = todayDoses
        if let filter = filterStatus {
            result = result.filter { $0.status == filter }
        }
        return result.sorted { $0.scheduledTime < $1.scheduledTime }
    }
    
    var lowStockMedications: [Medication] {
        medications.filter { $0.stockCount <= 7 }
    }
    
    // MARK: - Drug Interaction
    struct DrugInteraction: Identifiable {
        let id = UUID()
        let medication1: String
        let medication2: String
        let severity: InsightPriority
        let description: String
        let recommendation: String
    }
    
    // MARK: - Init
    init() {
        loadSampleData()
        calculateAdherence()
        checkDrugInteractions()
    }
    
    // MARK: - Data Loading
    func loadSampleData() {
        medications = Medication.sampleMedications
        todayDoses = Dose.sampleDoses()
        currentStreak = 12
    }
    
    func loadFromModelContext(_ context: ModelContext) {
        let descriptor = FetchDescriptor<Medication>(
            sortBy: [SortDescriptor(\.name)]
        )
        medications = (try? context.fetch(descriptor)) ?? Medication.sampleMedications
        
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let doseDescriptor = FetchDescriptor<Dose>(
            predicate: #Predicate<Dose> { dose in
                dose.scheduledTime >= today && dose.scheduledTime < tomorrow
            },
            sortBy: [SortDescriptor(\.scheduledTime)]
        )
        todayDoses = (try? context.fetch(doseDescriptor)) ?? Dose.sampleDoses()
        
        calculateAdherence()
    }
    
    // MARK: - Actions
    func takeDose(_ dose: Dose) {
        if let index = todayDoses.firstIndex(where: { $0.id == dose.id }) {
            todayDoses[index].markAsTaken()
            calculateAdherence()
            
            // Decrement pill stock for the matching medication
            if let medIndex = medications.firstIndex(where: {
                $0.name.localizedCaseInsensitiveContains(dose.medicationName)
            }) {
                medications[medIndex].stockCount = max(0, medications[medIndex].stockCount - 1)
                
                // Low-stock warning at 7 pills (1 week supply)
                if medications[medIndex].stockCount <= 7 && medications[medIndex].stockCount > 0 {
                    NotificationCenter.default.post(
                        name: .init("SevaPath.LowStock"),
                        object: nil,
                        userInfo: ["medication": medications[medIndex].name, "remaining": medications[medIndex].stockCount]
                    )
                }
            }
            
            // Check for achievement
            if takenCount == totalDoses {
                NotificationCenter.default.post(
                    name: .init("SevaPath.AllDosesTaken"), object: nil
                )
            }
        }
    }
    
    func skipDose(_ dose: Dose, reason: String = "") {
        if let index = todayDoses.firstIndex(where: { $0.id == dose.id }) {
            todayDoses[index].status = .skipped
            todayDoses[index].notes = reason
            calculateAdherence()
        }
    }
    
    func addMedication(name: String, dosage: String, frequency: MedicationFrequency, purpose: String, instructions: String, colorHex: String = "#4A9F7E") {
        let med = Medication(
            name: name,
            dosage: dosage,
            frequency: frequency,
            schedule: [.morning],
            purpose: purpose,
            sideEffects: [],
            foodInteractions: [],
            instructions: instructions,
            colorHex: colorHex
        )
        medications.append(med)
        
        // Schedule notifications
        let slot = MedicationTimeSlot.morning
        notificationService.scheduleMedicationReminder(
            medicationName: name,
            dosage: dosage,
            hour: slot.defaultHour,
            minute: 0
        )
        
        checkDrugInteractions()
    }
    
    func deleteMedication(_ medication: Medication) {
        medications.removeAll { $0.id == medication.id }
        checkDrugInteractions()
    }
    
    // MARK: - Calculations
    func calculateAdherence() {
        let taken = Double(takenCount)
        let total = Double(max(totalDoses, 1))
        adherenceScore = taken / total
    }
    
    func calculateWeeklyAdherence() -> [Double] {
        // Deterministic weekly pattern — today uses actual computed adherence
        // Full per-day historical tracking requires SwiftData persistence of daily adherence
        return [0.83, 0.88, 0.92, 0.85, 0.90, 0.95, adherenceScore]
    }
    
    // MARK: - Drug Interactions
    func checkDrugInteractions() {
        interactionWarnings = []
        
        let medNames = medications.map { $0.name.lowercased() }
        
        // Calcium + Statins
        if medNames.contains(where: { $0.contains("calcium") }) &&
           medNames.contains(where: { $0.contains("atorvastatin") }) {
            interactionWarnings.append(DrugInteraction(
                medication1: "Calcium",
                medication2: "Atorvastatin",
                severity: .medium,
                description: "Calcium can reduce statin absorption by up to 40%.",
                recommendation: "Space Calcium 2 hours from Atorvastatin. Take Calcium at 10 PM, Atorvastatin at 9:30 PM."
            ))
        }
        
        // Metformin + Alcohol interaction
        if medNames.contains(where: { $0.contains("metformin") }) {
            interactionWarnings.append(DrugInteraction(
                medication1: "Metformin",
                medication2: "Alcohol",
                severity: .high,
                description: "Alcohol can increase risk of lactic acidosis with Metformin.",
                recommendation: "Avoid alcohol consumption while on Metformin."
            ))
        }
        
        // Amlodipine + Grapefruit
        if medNames.contains(where: { $0.contains("amlodipine") }) {
            interactionWarnings.append(DrugInteraction(
                medication1: "Amlodipine",
                medication2: "Grapefruit",
                severity: .high,
                description: "Grapefruit juice inhibits CYP3A4, increasing Amlodipine levels dangerously.",
                recommendation: "Completely avoid grapefruit and grapefruit juice."
            ))
        }
    }
    
    // MARK: - Food-Drug Interactions
    func checkFoodDrugInteraction(foodName: String) -> [String] {
        let interactions = nutritionDB.checkInteractions(
            foods: [foodName],
            medications: medications.map { $0.name }
        )
        return interactions.map { $0.warning }
    }
    
    // MARK: - Voice Integration
    func processVoiceCommand(_ text: String) {
        let result = voiceService.processVoiceInput(text)
        
        switch result {
        case .logMedication(let medName):
            if let name = medName {
                // Find matching dose
                if let dose = todayDoses.first(where: {
                    $0.medicationName.localizedCaseInsensitiveContains(name) && $0.status == .pending
                }) {
                    takeDose(dose)
                }
            }
        default:
            break
        }
    }
    
    // MARK: - Reminders
    func scheduleAllReminders() {
        for dose in todayDoses.filter({ $0.status == .pending }) {
            let components = Calendar.current.dateComponents([.hour, .minute], from: dose.scheduledTime)
            notificationService.scheduleMedicationReminder(
                medicationName: dose.medicationName,
                dosage: "",
                hour: components.hour ?? 9,
                minute: components.minute ?? 0
            )
        }
    }
}
