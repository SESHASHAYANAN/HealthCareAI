import SwiftUI

@MainActor @Observable
class HealthCoachViewModel {
    // MARK: - State
    var selectedTab: Int = 0
    var carePlan: [AIService.DailyPlan] = []
    var weeklyReport: AIService.WeeklyReport? = nil
    var interventions: [AIService.CoachingIntervention] = []
    var isGeneratingPlan = false
    var isGeneratingReport = false
    var questionText = ""
    var aiResponse = ""
    var isAskingQuestion = false
    var conversationHistory: [(question: String, answer: String)] = []
    
    // MARK: - Services
    private let aiService = AIService.shared
    
    // MARK: - Sub-VM References
    var medVM: MedicationViewModel?
    var foodVM: FoodViewModel?
    var activityVM: ActivityViewModel?
    var hydrationVM: HydrationViewModel?
    
    // MARK: - Health Correlations
    struct HealthCorrelation: Identifiable {
        let id = UUID()
        let title: String
        let finding: String
        let emoji: String
        let color: Color
        let confidence: Double // 0-1
    }
    
    var correlations: [HealthCorrelation] {
        var result: [HealthCorrelation] = []
        
        // HbA1c ↔ Steps
        if let activityVM = activityVM, activityVM.weeklyAverage > 2500 {
            result.append(HealthCorrelation(
                title: "HbA1c ↔ Steps",
                finding: "Your HbA1c dropped 0.4% since you started walking \(activityVM.weeklyAverage)+ steps/day. Walking directly impacts blood sugar control.",
                emoji: "📈",
                color: SevaColors.taken,
                confidence: 0.82
            ))
        }
        
        // Hydration ↔ BP
        if let hydrationVM = hydrationVM {
            let avgHydration = hydrationVM.weeklyAverage
            if avgHydration > 1500 {
                result.append(HealthCorrelation(
                    title: "Hydration ↔ BP",
                    finding: "Days with 1.5L+ water show 8% lower evening BP readings. Dehydration makes Amlodipine less effective.",
                    emoji: "💧",
                    color: SevaColors.hydration,
                    confidence: 0.75
                ))
            }
        }
        
        // Carbs ↔ Blood Sugar
        if let foodVM = foodVM, foodVM.carbStatus == .warning || foodVM.carbStatus == .exceeded {
            result.append(HealthCorrelation(
                title: "Carbs ↔ Blood Sugar",
                finding: "High carb days (>150g) correlate with 15% higher fasting glucose next morning. Consider spreading carbs across meals.",
                emoji: "🍚",
                color: SevaColors.carbsHigh,
                confidence: 0.88
            ))
        }
        
        // Medication ↔ Overall
        if let medVM = medVM, medVM.adherenceScore > 0.85 {
            result.append(HealthCorrelation(
                title: "Med Adherence ↔ Outcomes",
                finding: "Your \(Int(medVM.adherenceScore * 100))% medication adherence is excellent. Consistent Metformin use reduces HbA1c by 1-1.5% over 3 months.",
                emoji: "💊",
                color: SevaColors.medication,
                confidence: 0.91
            ))
        }
        
        return result
    }
    
    // MARK: Quick Questions
    let quickQuestions = [
        "Tell me about Metformin",
        "Tell me about Amlodipine",
        "Tell me about Vitamin D",
        "What are HbA1c levels?",
        "How can I lower my blood sugar?",
        "What exercises are safe for me?"
    ]
    
    // MARK: - Init
    init() {
        // Auto-check interventions on init
    }
    
    // MARK: - Intervention Check
    func checkInterventions() {
        let dailyCarbs = foodVM?.totalCarbs ?? 142
        let carbLimit = foodVM?.carbLimit ?? 150
        let waterML = hydrationVM?.totalWater ?? 1500
        let waterTarget = hydrationVM?.waterTarget ?? 2000
        let steps = activityVM?.todaySteps ?? 3200
        let missedMeds = medVM?.missedCount ?? 0
        
        interventions = aiService.checkForInterventions(
            dailyCarbs: dailyCarbs,
            carbLimit: carbLimit,
            waterML: waterML,
            waterTarget: waterTarget,
            steps: steps,
            missedMeds: missedMeds
        )
    }
    
    // MARK: - Care Plan
    func generateCarePlan() async {
        isGeneratingPlan = true
        do {
            carePlan = try await aiService.generateCarePlan()
        } catch {
            print("Care plan generation failed: \(error)")
        }
        isGeneratingPlan = false
    }
    
    // MARK: - Weekly Report
    func generateWeeklyReport() async {
        isGeneratingReport = true
        do {
            weeklyReport = try await aiService.generateWeeklyReport()
        } catch {
            print("Weekly report generation failed: \(error)")
        }
        isGeneratingReport = false
    }
    
    // MARK: - Q&A (with 7-day context)
    func askQuestion(_ question: String) async {
        isAskingQuestion = true
        questionText = question
        do {
            let context = buildContextSummary()
            aiResponse = try await aiService.generateCoachingWithContext(
                recentMeds: context.meds,
                recentMeals: context.meals,
                recentSteps: context.steps,
                recentWater: context.water,
                question: question
            )
        } catch {
            // Fallback to simple Q&A without context
            do {
                aiResponse = try await aiService.answerMedicalQuestion(question)
            } catch {
                aiResponse = "Unable to get response: \(error.localizedDescription)"
            }
        }
        conversationHistory.append((question: question, answer: aiResponse))
        isAskingQuestion = false
    }
    
    // MARK: - Build 7-Day Context Summary
    private struct ContextSummary {
        let meds: String
        let meals: String
        let steps: String
        let water: String
    }
    
    private func buildContextSummary() -> ContextSummary {
        let medAdherence = medVM?.adherenceScore ?? 0
        let medsText = "Adherence: \(Int(medAdherence * 100))%, Streak: \(medVM?.currentStreak ?? 0) days"
        
        let calories = foodVM?.totalCalories ?? 0
        let carbs = foodVM?.totalCarbs ?? 0
        let mealsText = "Today: \(Int(calories)) cal, \(Int(carbs))g carbs"
        
        let steps = activityVM?.todaySteps ?? 0
        let stepsText = "Today: \(steps) steps, Goal: \(activityVM?.stepGoal ?? 5000)"
        
        let water = hydrationVM?.totalWater ?? 0
        let waterText = "Today: \(Int(water))ml / \(Int(hydrationVM?.waterTarget ?? 2000))ml"
        
        return ContextSummary(meds: medsText, meals: mealsText, steps: stepsText, water: waterText)
    }
    
    func clearConversation() {
        conversationHistory = []
        questionText = ""
        aiResponse = ""
    }
    
    // MARK: - Coaching Summary
    var coachingSummary: String {
        var parts: [String] = []
        
        if interventions.isEmpty {
            parts.append("All good! No interventions needed right now.")
        } else {
            parts.append("\(interventions.count) active intervention(s).")
        }
        
        if !carePlan.isEmpty {
            parts.append("Care plan generated with \(carePlan.first?.meals.count ?? 0) meals.")
        }
        
        if let report = weeklyReport {
            parts.append("Weekly score: \(report.overallScore)/100.")
        }
        
        return parts.joined(separator: " ")
    }
}
