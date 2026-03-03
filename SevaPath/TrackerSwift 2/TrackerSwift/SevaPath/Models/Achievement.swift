import Foundation
import SwiftData

@Model
class Achievement {
    var id: UUID
    var typeRaw: String
    var tierRaw: String
    var title: String
    var descriptionText: String
    var unlockedDate: Date?
    var progress: Double // 0.0 to 1.0
    var isUnlocked: Bool
    var iconName: String
    
    var type: AchievementType {
        get { AchievementType(rawValue: typeRaw) ?? .medicationStreak }
        set { typeRaw = newValue.rawValue }
    }
    
    var tier: AchievementTier {
        get { AchievementTier(rawValue: tierRaw) ?? .bronze }
        set { tierRaw = newValue.rawValue }
    }
    
    init(
        type: AchievementType,
        tier: AchievementTier,
        title: String,
        description: String,
        progress: Double = 0.0,
        iconName: String = ""
    ) {
        self.id = UUID()
        self.typeRaw = type.rawValue
        self.tierRaw = tier.rawValue
        self.title = title
        self.descriptionText = description
        self.progress = progress
        self.isUnlocked = progress >= 1.0
        self.iconName = iconName.isEmpty ? type.icon : iconName
        if isUnlocked {
            self.unlockedDate = Date()
        }
    }
    
    func unlock() {
        self.progress = 1.0
        self.isUnlocked = true
        self.unlockedDate = Date()
    }
    
    static func allAchievements() -> [Achievement] {
        [
            // Medication Mastery
            Achievement(type: .medicationStreak, tier: .bronze, title: "First Week", description: "7-day perfect medication adherence", progress: 1.0, iconName: "pill.fill"),
            Achievement(type: .medicationStreak, tier: .silver, title: "Monthly Champion", description: "30-day perfect adherence", progress: 0.6),
            Achievement(type: .medicationStreak, tier: .gold, title: "Quarter Master", description: "90-day perfect adherence", progress: 0.2),
            Achievement(type: .medicationStreak, tier: .diamond, title: "Health Guardian", description: "180-day perfect adherence", progress: 0.08),
            
            // Nutrition Warrior
            Achievement(type: .nutritionConsistency, tier: .bronze, title: "Carb Controller", description: "7 days under carb limit", progress: 0.85, iconName: "leaf.fill"),
            Achievement(type: .nutritionConsistency, tier: .silver, title: "Protein Champion", description: "7 days hitting protein target", progress: 0.4),
            Achievement(type: .nutritionConsistency, tier: .gold, title: "Balanced Eater", description: "30 days balanced macros", progress: 0.15),
            
            // Activity Star
            Achievement(type: .activityMilestone, tier: .bronze, title: "First Steps", description: "2,000 steps in one day", progress: 1.0, iconName: "figure.walk"),
            Achievement(type: .activityMilestone, tier: .silver, title: "Walking Warrior", description: "5,000 steps in one day", progress: 0.84),
            Achievement(type: .activityMilestone, tier: .gold, title: "Workout Streak", description: "7 consecutive workout days", progress: 0.85),
            Achievement(type: .activityMilestone, tier: .diamond, title: "Marathon Month", description: "150,000 steps in 30 days", progress: 0.45),
            
            // Hydration Hero
            Achievement(type: .hydrationStreak, tier: .bronze, title: "Water Warrior", description: "7 days hitting 2L target", progress: 0.57, iconName: "drop.fill"),
            Achievement(type: .hydrationStreak, tier: .silver, title: "Hydration Streak", description: "30 days consistent hydration", progress: 0.2)
        ]
    }
}
