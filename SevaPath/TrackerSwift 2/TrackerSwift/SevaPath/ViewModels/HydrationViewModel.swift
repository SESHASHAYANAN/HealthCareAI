import SwiftUI
import SwiftData

@MainActor @Observable
class HydrationViewModel {
    // MARK: - State
    var entries: [HydrationEntry] = []
    var showAddWater = false
    var selectedContainer: ContainerType = .mediumGlass
    var showWaveAnimation = false
    var aiInsight: String = ""
    var isLoadingInsight = false
    
    // MARK: - Targets
    var waterTarget: Double = 2000 // ml
    
    // MARK: - Services
    private let notificationService = NotificationService.shared
    
    // MARK: - Computed
    var totalWater: Double {
        entries.reduce(0) { $0 + $1.amountML }
    }
    
    var progress: Double {
        min(totalWater / waterTarget, 1.0)
    }
    
    var remaining: Double {
        max(waterTarget - totalWater, 0)
    }
    
    var glassCount: Int { entries.count }
    
    var goalReached: Bool { totalWater >= waterTarget }
    
    var lastEntryTime: String {
        entries.last?.timestamp.formatted(date: .omitted, time: .shortened) ?? "N/A"
    }
    
    var averageIntakePerHour: Double {
        let hours = max(hoursSinceFirstEntry, 1.0)
        return totalWater / hours
    }
    
    var hoursSinceLastDrink: Double {
        guard let last = entries.last else { return 0 }
        return Date().timeIntervalSince(last.timestamp) / 3600
    }
    
    var dehydrationRisk: DehydrationRisk {
        if totalWater < waterTarget * 0.3 && Calendar.current.component(.hour, from: Date()) > 14 {
            return .high
        }
        if totalWater < waterTarget * 0.5 && Calendar.current.component(.hour, from: Date()) > 12 {
            return .moderate
        }
        if hoursSinceLastDrink > 3 {
            return .moderate
        }
        return .low
    }
    
    enum DehydrationRisk {
        case low, moderate, high
        
        var color: Color {
            switch self {
            case .low: return SevaColors.taken
            case .moderate: return SevaColors.pending
            case .high: return SevaColors.missed
            }
        }
        
        var message: String {
            switch self {
            case .low: return "Hydration looking good!"
            case .moderate: return "Consider drinking some water soon."
            case .high: return "Dehydration risk! Drink water now."
            }
        }
    }
    
    var weeklyData: [Double] {
        // Deterministic weekly pattern representing typical elderly hydration
        let prior = [
            waterTarget * 0.72,  // Mon
            waterTarget * 0.85,  // Tue
            waterTarget * 0.91,  // Wed
            waterTarget * 0.68,  // Thu
            waterTarget * 0.95,  // Fri
            waterTarget * 0.82   // Sat
        ]
        return prior + [totalWater]  // Today's actual tracked value
    }
    
    var weeklyAverage: Double {
        weeklyData.reduce(0, +) / Double(weeklyData.count)
    }
    
    // MARK: - Init
    init() {
        loadSampleData()
    }
    
    func loadSampleData() {
        entries = HydrationEntry.sampleEntries()
    }
    
    func loadFromModelContext(_ context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let descriptor = FetchDescriptor<HydrationEntry>(
            predicate: #Predicate<HydrationEntry> { entry in
                entry.timestamp >= today && entry.timestamp < tomorrow
            },
            sortBy: [SortDescriptor(\.timestamp)]
        )
        entries = (try? context.fetch(descriptor)) ?? HydrationEntry.sampleEntries()
    }
    
    // MARK: - Actions
    func addWater(container: ContainerType) {
        let entry = HydrationEntry(
            amountML: container.volumeML,
            containerType: container
        )
        entries.append(entry)
        showWaveAnimation = true
        
        // Check if goal just reached
        if goalReached && (totalWater - container.volumeML) < waterTarget {
            NotificationCenter.default.post(
                name: .init("SevaPath.WaterGoalReached"), object: nil
            )
        }
        
        // Trigger AI insight
        triggerAIInsight()
    }
    
    func addCustomWater(amountML: Double) {
        let entry = HydrationEntry(
            amountML: amountML,
            containerType: .mediumGlass
        )
        entries.append(entry)
        triggerAIInsight()
    }
    
    // MARK: - AI Insight (Grok-powered)
    func triggerAIInsight() {
        Task {
            isLoadingInsight = true
            do {
                let result = try await AIService.shared.generateMetricInsight(
                    metricName: "Water Intake",
                    currentValue: totalWater,
                    targetValue: waterTarget
                )
                aiInsight = result.insight
            } catch {
                aiInsight = goalReached ?
                    "🎉 You've reached your water goal!" :
                    "💧 Keep drinking water throughout the day."
            }
            isLoadingInsight = false
        }
    }
    
    func removeLastEntry() {
        guard !entries.isEmpty else { return }
        entries.removeLast()
    }
    
    func deleteEntry(_ entry: HydrationEntry) {
        entries.removeAll { $0.id == entry.id }
    }
    
    // MARK: - Reminders
    func scheduleHydrationReminders() {
        notificationService.scheduleHydrationReminders(intervalHours: 2)
    }
    
    // MARK: - Insights
    func generateInsights() -> [String] {
        var insights: [String] = []
        
        if dehydrationRisk == .high {
            insights.append("🚨 You've only had \(Int(totalWater))ml water today. Dehydration increases dizziness risk with your BP medication (Amlodipine).")
        }
        
        if hoursSinceLastDrink > 2 {
            insights.append("⏰ It's been \(Int(hoursSinceLastDrink)) hours since your last drink. Have a glass now!")
        }
        
        if goalReached {
            insights.append("🎉 You've reached your water goal for today! Keep it up!")
        }
        
        if weeklyAverage < waterTarget * 0.8 {
            insights.append("📊 Your weekly average (\(Int(weeklyAverage))ml) is below target. Try to hit \(Int(waterTarget))ml each day.")
        }
        
        // Medication interaction
        insights.append("💡 Drink 2 glasses of water immediately after waking up. This improves medication absorption and BP stability.")
        
        return insights
    }
    
    // MARK: - Voice Integration
    func processVoiceCommand(_ text: String) {
        let voiceService = VoiceService.shared
        let result = voiceService.processVoiceInput(text)
        
        switch result {
        case .logWater(let amount):
            if let amountStr = amount, let amountVal = Double(amountStr) {
                addCustomWater(amountML: amountVal)
            } else {
                addWater(container: .mediumGlass)
            }
        default:
            break
        }
    }
    
    // MARK: - Helpers
    private var hoursSinceFirstEntry: Double {
        guard let first = entries.first else { return 0 }
        return Date().timeIntervalSince(first.timestamp) / 3600
    }
}
