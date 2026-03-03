import Foundation
import SwiftData

@Model
class HealthInsight {
    var id: UUID
    var generatedDate: Date
    var insightTypeRaw: String
    var priorityRaw: String
    var title: String
    var descriptionText: String
    var actionable: Bool
    var recommendedAction: String?
    var dismissed: Bool
    
    var insightType: InsightType {
        get { InsightType(rawValue: insightTypeRaw) ?? .medicationPattern }
        set { insightTypeRaw = newValue.rawValue }
    }
    
    var priority: InsightPriority {
        get { InsightPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }
    
    init(
        insightType: InsightType,
        priority: InsightPriority,
        title: String,
        description: String,
        actionable: Bool = true,
        recommendedAction: String? = nil
    ) {
        self.id = UUID()
        self.generatedDate = Date()
        self.insightTypeRaw = insightType.rawValue
        self.priorityRaw = priority.rawValue
        self.title = title
        self.descriptionText = description
        self.actionable = actionable
        self.recommendedAction = recommendedAction
        self.dismissed = false
    }
    
    /// Generates health insights from actual tracked data
    /// Accepts real values as parameters — no sample data regeneration
    static func generateInsights(
        currentProtein: Double,
        proteinTarget: Double,
        currentWater: Double,
        waterTarget: Double,
        steps: Int
    ) -> [HealthInsight] {
        let hour = Calendar.current.component(.hour, from: Date())
        var insights: [HealthInsight] = []
        
        // Dynamic medication adherence insight
        if hour > 14 {
            insights.append(HealthInsight(
                insightType: .medicationPattern,
                priority: .high,
                title: "Afternoon Medication Check",
                description: "It's past 2 PM — have you taken your afternoon medication? Amlodipine works best when taken consistently at the same time.",
                recommendedAction: "Take Amlodipine now if not already taken"
            ))
        }
        
        // Dynamic nutrition insight based on actual intake
        if currentProtein < proteinTarget * 0.7 && hour > 15 {
            insights.append(HealthInsight(
                insightType: .nutritionTrend,
                priority: .medium,
                title: "Protein Intake Needs Attention",
                description: "Your protein is at \(Int(currentProtein))g/\(Int(proteinTarget))g target. Low protein affects muscle health with your arthritis condition.",
                recommendedAction: "Add paneer, egg, or dal to your next meal"
            ))
        }
        
        // Dynamic activity insight based on actual steps
        if steps > 3000 {
            insights.append(HealthInsight(
                insightType: .activityAlert,
                priority: .low,
                title: "Great Walking Progress! 🎉",
                description: "You've walked \(steps) steps today! Consistent walking helps control blood sugar levels for diabetic patients.",
                actionable: false
            ))
        } else if hour > 16 && steps < 1500 {
            insights.append(HealthInsight(
                insightType: .activityAlert,
                priority: .medium,
                title: "Movement Reminder",
                description: "Only \(steps) steps so far. Even a gentle 10-minute walk can help manage your blood sugar levels.",
                recommendedAction: "Take a short walk around the house"
            ))
        }
        
        // Dynamic hydration insight based on actual water intake
        if currentWater < waterTarget * 0.5 && hour > 14 {
            insights.append(HealthInsight(
                insightType: .hydrationWarning,
                priority: .medium,
                title: "Hydration Below Target",
                description: "You've had \(Int(currentWater))ml of \(Int(waterTarget))ml target. Dehydration can reduce the effectiveness of your blood pressure medication.",
                recommendedAction: "Drink 2 glasses of water in the next hour"
            ))
        }
        
        // Health correlation (always show — educational)
        insights.append(HealthInsight(
            insightType: .healthCorrelation,
            priority: .high,
            title: "Activity ↔ Blood Sugar Connection",
            description: "Research shows regular walking at 3,000+ steps/day can reduce HbA1c by 0.3-0.5% over 3 months. Your current daily average supports this improvement.",
            actionable: false
        ))
        
        return insights
    }
    
    /// Legacy compatibility wrapper — calls generateInsights with default values
    static func sampleInsights() -> [HealthInsight] {
        let currentProtein = FoodEntry.sampleEntries().reduce(0.0) { $0 + $1.totalProtein }
        let currentWater = HydrationEntry.sampleEntries().reduce(0.0) { $0 + $1.amountML }
        return generateInsights(
            currentProtein: currentProtein,
            proteinTarget: 60.0,
            currentWater: currentWater,
            waterTarget: 2000.0,
            steps: HealthKitService.shared.todaySteps
        )
    }
}
