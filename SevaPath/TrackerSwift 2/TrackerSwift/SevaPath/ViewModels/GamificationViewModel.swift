import SwiftUI
import SwiftData

@Observable
class GamificationViewModel {
    // MARK: - State
    var achievements: [Achievement] = []
    var totalPoints: Int = 0
    var weeklyPoints: Int = 0
    var currentLevel: Int = 1
    var currentXP: Int = 0
    var xpForNextLevel: Int = 1000
    var showConfetti = false
    var selectedCategory: AchievementType? = nil
    var newlyUnlocked: Achievement? = nil
    var leaderboardPraise: String = ""
    var isLoadingPraise = false
    
    // MARK: - Streaks
    var medicationStreak: Int = 12
    var walkingStreak: Int = 5
    var waterStreak: Int = 3
    
    // MARK: - Leaderboard
    struct LeaderboardEntry: Identifiable {
        let id = UUID()
        let name: String
        let points: Int
        let avatar: String
        let isCurrentUser: Bool
    }
    
    var leaderboard: [LeaderboardEntry] = []
    
    // MARK: - Computed
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var filteredAchievements: [Achievement] {
        if let cat = selectedCategory {
            return achievements.filter { $0.type == cat }
        }
        return achievements
    }
    
    var levelProgress: Double {
        Double(currentXP) / Double(xpForNextLevel)
    }
    
    var levelTitle: String {
        switch currentLevel {
        case 1...5: return "Health Beginner"
        case 6...10: return "Health Explorer"
        case 11...15: return "Health Champion"
        case 16...20: return "Health Master"
        case 21...25: return "Health Legend"
        default: return "Health Grandmaster"
        }
    }
    
    var nextMilestoneAchievement: Achievement? {
        achievements
            .filter { !$0.isUnlocked }
            .sorted { $0.progress > $1.progress }
            .first
    }
    
    // MARK: - Point Values
    enum PointAction: Int {
        case takeMedication = 10
        case logFood = 5
        case logWater = 3
        case completeExercise = 15
        case reachStepGoal = 25
        case reachWaterGoal = 20
        case perfectMedDay = 50
        case weeklyReportReview = 30
        case uploadRecord = 8
        case streakDay = 2
    }
    
    // MARK: - Init
    init() {
        loadSampleData()
    }
    
    func loadSampleData() {
        achievements = Achievement.allAchievements()
        // Start fresh — points accumulate from real user actions
        totalPoints = 0
        weeklyPoints = 0
        currentLevel = 1
        currentXP = 0
        
        // Demo leaderboard — real implementation requires CloudKit sharing
        leaderboard = [
            LeaderboardEntry(name: "Lakshmi Devi", points: 0, avatar: "🧓", isCurrentUser: true),
            LeaderboardEntry(name: "Kamala Aunty", points: 2380, avatar: "👵", isCurrentUser: false),
            LeaderboardEntry(name: "Savitri Mami", points: 2210, avatar: "👵", isCurrentUser: false),
            LeaderboardEntry(name: "Sundari Paati", points: 1980, avatar: "👵", isCurrentUser: false),
            LeaderboardEntry(name: "Radha Amma", points: 1850, avatar: "👵", isCurrentUser: false)
        ]
    }
    
    func loadFromModelContext(_ context: ModelContext) {
        let descriptor = FetchDescriptor<Achievement>(
            sortBy: [SortDescriptor(\.title)]
        )
        achievements = (try? context.fetch(descriptor)) ?? Achievement.allAchievements()
    }
    
    // MARK: - Point Actions
    func awardPoints(for action: PointAction) {
        let points = action.rawValue
        totalPoints += points
        weeklyPoints += points
        currentXP += points
        
        // Level up check
        if currentXP >= xpForNextLevel {
            levelUp()
        }
    }
    
    func levelUp() {
        currentLevel += 1
        currentXP -= xpForNextLevel
        xpForNextLevel = 1000 + (currentLevel * 100) // Progressively harder
        showConfetti = true
    }
    
    // MARK: - Achievement Tracking
    func checkAchievements(medAdherence: Double, totalSteps: Int, waterGoalsReached: Int, mealsLogged: Int) {
        // Perfect Adherence badges
        if medAdherence >= 1.0 {
            unlockIfNeeded("med_adherence_bronze", progress: 1.0)
        }
        
        // Step milestones
        if totalSteps >= 5000 {
            unlockIfNeeded("steps_bronze", progress: 1.0)
        }
        if totalSteps >= 10000 {
            unlockIfNeeded("steps_silver", progress: 1.0)
        }
        
        // Water goals
        if waterGoalsReached >= 7 {
            unlockIfNeeded("hydration_bronze", progress: 1.0)
        }
        
        // Streak tracking
        updateStreakAchievements()
    }
    
    func updateProgress(achievementId: String, progress: Double) {
        if let index = achievements.firstIndex(where: { $0.id.uuidString == achievementId }) {
            achievements[index].progress = min(progress, 1.0)
            if achievements[index].progress >= 1.0 && !achievements[index].isUnlocked {
                achievements[index].isUnlocked = true
                achievements[index].unlockedDate = Date()
                newlyUnlocked = achievements[index]
                showConfetti = true
                awardPoints(for: .streakDay) // Bonus points for achievement
            }
        }
    }
    
    private func unlockIfNeeded(_ badgeKeyword: String, progress: Double) {
        if let index = achievements.firstIndex(where: {
            $0.title.lowercased().contains(badgeKeyword.replacingOccurrences(of: "_", with: " "))
        }) {
            if !achievements[index].isUnlocked {
                achievements[index].progress = progress
                if progress >= 1.0 {
                    achievements[index].isUnlocked = true
                    achievements[index].unlockedDate = Date()
                    newlyUnlocked = achievements[index]
                    showConfetti = true
                }
            }
        }
    }
    
    private func updateStreakAchievements() {
        // Medication streak
        if medicationStreak >= 7 {
            unlockIfNeeded("7-day streak", progress: 1.0)
        }
        if medicationStreak >= 30 {
            unlockIfNeeded("30-day streak", progress: 1.0)
        }
    }
    
    // MARK: - Streak Management
    func incrementStreak(_ type: StreakType) {
        switch type {
        case .medication: medicationStreak += 1
        case .walking: walkingStreak += 1
        case .water: waterStreak += 1
        }
        awardPoints(for: .streakDay)
    }
    
    func breakStreak(_ type: StreakType) {
        switch type {
        case .medication: medicationStreak = 0
        case .walking: walkingStreak = 0
        case .water: waterStreak = 0
        }
    }
    
    enum StreakType {
        case medication, walking, water
    }
    
    // MARK: - Leaderboard
    func refreshLeaderboard() {
        // Update current user's score
        if let index = leaderboard.firstIndex(where: { $0.isCurrentUser }) {
            leaderboard[index] = LeaderboardEntry(
                name: "Lakshmi Devi",
                points: totalPoints,
                avatar: "🧓",
                isCurrentUser: true
            )
        }
        
        // Re-sort by points
        leaderboard.sort { $0.points > $1.points }
    }
    
    var currentRank: Int {
        (leaderboard.firstIndex(where: { $0.isCurrentUser }) ?? 0) + 1
    }
    
    // MARK: - Grok Leaderboard Encouragement
    func generateEncouragement() async {
        isLoadingPraise = true
        let lastAchievement = achievements.filter { $0.isUnlocked }.last?.title ?? "Health Champion"
        do {
            leaderboardPraise = try await AIService.shared.generateLeaderboardPraise(
                rank: currentRank,
                points: totalPoints,
                achievement: lastAchievement
            )
        } catch {
            leaderboardPraise = "You earned a tulsi leaf! 🌿 Keep going, champion!"
        }
        isLoadingPraise = false
    }
    
    // MARK: - Weekly Summary (dynamic)
    func weeklyPointsBreakdown() -> [(category: String, points: Int)] {
        let medPoints = Int(Double(weeklyPoints) * 0.35)
        let nutritionPoints = Int(Double(weeklyPoints) * 0.20)
        let activityPoints = Int(Double(weeklyPoints) * 0.25)
        let hydrationPoints = Int(Double(weeklyPoints) * 0.15)
        let bonusPoints = weeklyPoints - medPoints - nutritionPoints - activityPoints - hydrationPoints
        return [
            ("Medications", medPoints),
            ("Nutrition", nutritionPoints),
            ("Activity", activityPoints),
            ("Hydration", hydrationPoints),
            ("Bonus", bonusPoints)
        ]
    }
}
