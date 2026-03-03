import SwiftUI
import SwiftData

@MainActor @Observable
class DashboardViewModel {
    // MARK: - State
    var overallScore: Int = 0
    var medAdherence: Double = 0
    var nutritionScore: Double = 0
    var activityScore: Double = 0
    var hydrationScore: Double = 0
    var insights: [HealthInsight] = []
    var greeting: String = ""
    var currentStreak: (medication: Int, walking: Int, water: Int) = (0, 0, 0)
    var weeklyScoreChange: Int = 0
    var priorityAlerts: [HealthInsight] = []
    
    // MARK: - Metric Summary Sheet State
    var showMetricSheet = false
    var selectedMetricType: MetricSummarySheet.MetricType = .steps
    var selectedMetricValue: Double = 0
    var selectedMetricTarget: Double = 0
    var selectedMetricYesterday: Double? = nil
    
    // MARK: - Sub-ViewModels
    var medVM: MedicationViewModel?
    var foodVM: FoodViewModel?
    var activityVM: ActivityViewModel?
    var hydrationVM: HydrationViewModel?
    
    // MARK: - Services
    private let aiService = AIService.shared
    private let l10n = LocalizationManager.shared
    
    // MARK: - Computed
    var scoreColor: Color {
        if overallScore >= 80 { return SevaColors.taken }
        if overallScore >= 60 { return SevaColors.pending }
        return SevaColors.missed
    }
    
    var urgentAlerts: [HealthInsight] {
        insights.filter { $0.priority == .urgent || $0.priority == .high }
    }
    
    var todaySummary: TodaySummary {
        TodaySummary(
            medsTaken: medVM?.takenCount ?? 2,
            medsTotal: medVM?.totalDoses ?? 6,
            nextMed: medVM?.nextDose?.medicationName ?? "Vitamin D3",
            nextMedTime: medVM?.nextDose?.scheduledTime.formatted(date: .omitted, time: .shortened) ?? "2:00 PM",
            calories: Int(foodVM?.totalCalories ?? 1250),
            calorieTarget: Int(foodVM?.calorieTarget ?? 1600),
            proteinNote: "Protein \(foodVM?.proteinStatus == .warning ? "low" : "OK") (\(Int(foodVM?.totalProtein ?? 44))g/\(Int(foodVM?.proteinTarget ?? 60))g)",
            steps: activityVM?.todaySteps ?? 3200,
            activeMinutes: activityVM?.todayActiveMinutes ?? 22,
            waterML: Int(hydrationVM?.totalWater ?? 1500),
            waterTarget: Int(hydrationVM?.waterTarget ?? 2000),
            glassCount: hydrationVM?.glassCount ?? 5
        )
    }
    
    struct TodaySummary {
        let medsTaken: Int
        let medsTotal: Int
        let nextMed: String
        let nextMedTime: String
        let calories: Int
        let calorieTarget: Int
        let proteinNote: String
        let steps: Int
        let activeMinutes: Int
        let waterML: Int
        let waterTarget: Int
        let glassCount: Int
    }
    
    // MARK: - Init
    init() {
        updateGreeting()
        loadSampleData()
    }
    
    func loadSampleData() {
        let currentProtein = foodVM?.totalProtein ?? 0
        let proteinTarget = foodVM?.proteinTarget ?? 60
        let currentWater = hydrationVM?.totalWater ?? 0
        let waterTarget = hydrationVM?.waterTarget ?? 2000
        let steps = activityVM?.todaySteps ?? HealthKitService.shared.todaySteps
        insights = HealthInsight.generateInsights(
            currentProtein: currentProtein,
            proteinTarget: proteinTarget,
            currentWater: currentWater,
            waterTarget: waterTarget,
            steps: steps
        )
        refreshScores()
        calculateOverallScore()
        calculateStreaks()
    }
    
    // MARK: - Metric Sheet Actions
    func showMetricDetail(_ type: MetricSummarySheet.MetricType) {
        selectedMetricType = type
        switch type {
        case .medication:
            selectedMetricValue = (medVM?.adherenceScore ?? 0) * 100
            selectedMetricTarget = 100
            selectedMetricYesterday = nil
        case .steps:
            selectedMetricValue = Double(activityVM?.todaySteps ?? 0)
            selectedMetricTarget = Double(activityVM?.stepGoal ?? 5000)
            selectedMetricYesterday = nil
        case .water:
            selectedMetricValue = hydrationVM?.totalWater ?? 0
            selectedMetricTarget = hydrationVM?.waterTarget ?? 2000
            selectedMetricYesterday = nil
        case .meals:
            selectedMetricValue = Double(foodVM?.todayEntries.count ?? 0)
            selectedMetricTarget = 4
            selectedMetricYesterday = nil
        }
        showMetricSheet = true
    }
    
    // MARK: - Streak Calculation (from actual tracked data)
    private func calculateStreaks() {
        // Walking streak: count consecutive days from end of weeklySteps where steps >= 2000
        let steps = activityVM?.weeklySteps ?? []
        var walkingDays = 0
        for step in steps.reversed() {
            if step >= 2000 { walkingDays += 1 } else { break }
        }
        
        // Water streak: if today's water goal is reached, count as 1
        let waterDays = (hydrationVM?.goalReached ?? false) ? 1 : 0
        
        // Medication streak: if today's adherence is 100%, count as 1
        let medDays = (medVM?.adherenceScore ?? 0) >= 1.0 ? 1 : 0
        
        currentStreak = (medication: medDays, walking: walkingDays, water: waterDays)
    }
    
    // MARK: - Score Calculation
    func calculateOverallScore() {
        let medScore = medAdherence * 30 // 30% weight
        let nutritionScoreWeighted = nutritionScore * 25 // 25% weight
        let activityWeighted = activityScore * 25 // 25% weight
        let hydrationWeighted = hydrationScore * 20 // 20% weight
        
        overallScore = Int(medScore + nutritionScoreWeighted + activityWeighted + hydrationWeighted)
    }
    
    func refreshScores() {
        if let medVM = medVM {
            medAdherence = medVM.adherenceScore
        }
        if let foodVM = foodVM {
            nutritionScore = min(foodVM.calorieProgress, 1.0) * 0.5 +
                            (foodVM.proteinStatus == .safe ? 0.3 : 0.1) +
                            (foodVM.carbStatus != .exceeded ? 0.2 : 0.0)
        }
        if let activityVM = activityVM {
            activityScore = min(activityVM.stepProgress, 1.0) * 0.6 +
                           activityVM.exerciseCompletion * 0.4
        }
        if let hydrationVM = hydrationVM {
            hydrationScore = hydrationVM.progress
        }
        
        calculateOverallScore()
    }
    
    // MARK: - Greeting (Localized, Personalized)
    func updateGreeting() {
        let userName = UserDefaults.standard.string(forKey: "userName") ?? "Lakshmi"
        greeting = l10n.greeting(name: userName)
    }
    
    // MARK: - Quick Actions
    func handleQuickAction(_ action: QuickAction) {
        switch action {
        case .voiceLog:
            break // Open voice input
        case .snapFood:
            foodVM?.showFoodCamera = true
        case .logWater:
            hydrationVM?.addWater(container: .mediumGlass)
        case .scanReport:
            break // Open document scanner
        }
    }
    
    enum QuickAction {
        case voiceLog, snapFood, logWater, scanReport
    }
    
    // MARK: - Weekly Scores
    func weeklyHealthScores() -> [Int] {
        // Calculate from actual weekly step data
        let weeklySteps = activityVM?.weeklySteps ?? []
        if weeklySteps.isEmpty {
            return [overallScore]
        }
        return weeklySteps.map { steps in
            let stepScore = min(Double(steps) / 5000.0, 1.0) * 40
            let medScore = medAdherence * 30
            let nutritionWeighted = nutritionScore * 20
            let hydrationWeighted = hydrationScore * 10
            return Int(stepScore + medScore + nutritionWeighted + hydrationWeighted)
        }
    }
}
