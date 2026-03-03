import SwiftUI
import SwiftData

@MainActor @Observable
class ActivityViewModel {
    // MARK: - State
    var todaySteps: Int = 0
    var todayDistance: Double = 0
    var todayFloors: Int = 0
    var todayCaloriesBurned: Double = 0
    var todayActiveMinutes: Int = 0
    var exercises: [ExerciseSession] = []
    var weeklySteps: [Int] = []
    var isWorkoutActive = false
    var activeWorkout: ExerciseSession? = nil
    var workoutTimer: Int = 0
    var showExerciseDetail = false
    var selectedExercise: ExerciseSession? = nil
    
    // MARK: - Targets
    var stepTarget: Int = 5000
    var activeMinuteTarget: Int = 30
    var caloriesBurnedTarget: Double = 200
    
    // MARK: - AI Insight
    var aiInsight: String = ""
    var isLoadingInsight = false
    
    // MARK: - Computed Alias
    var stepGoal: Int { stepTarget }
    
    // MARK: - Services
    private let healthKit = HealthKitService.shared
    private let aiService = AIService.shared
    
    // MARK: - Computed
    var stepProgress: Double { Double(todaySteps) / Double(stepTarget) }
    var stepsRemaining: Int { max(stepTarget - todaySteps, 0) }
    var stepGoalReached: Bool { todaySteps >= stepTarget }
    
    var activeMinuteProgress: Double { Double(todayActiveMinutes) / Double(activeMinuteTarget) }
    var caloriesBurnedProgress: Double { todayCaloriesBurned / caloriesBurnedTarget }
    
    var completedExercises: Int { exercises.filter { $0.completed }.count }
    var totalExercises: Int { exercises.count }
    var exerciseCompletion: Double {
        totalExercises == 0 ? 0 : Double(completedExercises) / Double(totalExercises)
    }
    
    var distanceKm: Double { todayDistance / 1000 }
    
    var activityScore: Int {
        let stepScore = min(stepProgress, 1.0) * 40
        let exerciseScore = exerciseCompletion * 30
        let activeScore = min(activeMinuteProgress, 1.0) * 30
        return Int(stepScore + exerciseScore + activeScore)
    }
    
    var dayLabels: [String] { ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Today"] }
    
    var weeklyAverage: Int {
        weeklySteps.isEmpty ? 0 : weeklySteps.reduce(0, +) / weeklySteps.count
    }
    
    var bestDay: Int { weeklySteps.max() ?? 0 }
    
    var weekOverWeekChange: Double {
        guard weeklySteps.count >= 7 else { return 0 }
        let thisWeekAvg = Double(weeklySteps.suffix(7).reduce(0, +)) / 7.0
        let prevWeekAvg = Double(weeklySteps.prefix(3).reduce(0, +)) / max(Double(weeklySteps.prefix(3).count), 1)
        return ((thisWeekAvg - prevWeekAvg) / prevWeekAvg) * 100
    }
    
    // MARK: - Init
    init() {
        Task {
            await loadInitialData()
        }
    }
    
    func loadSampleData() {
        todaySteps = healthKit.todaySteps
        todayDistance = healthKit.todayDistance
        todayFloors = healthKit.todayFloors
        todayCaloriesBurned = healthKit.todayCaloriesBurned
        todayActiveMinutes = healthKit.todayActiveMinutes
        exercises = ExerciseSession.sampleExercises
        weeklySteps = [2850, 3420, 2680, 3100, 2950, 3250] + [todaySteps]
    }
    
    private func loadInitialData() async {
        _ = await healthKit.requestAuthorization()
        loadSampleData()
    }
    
    // MARK: - Step Tracking
    func refreshSteps() {
        todaySteps = healthKit.todaySteps
        todayDistance = healthKit.todayDistance
        todayFloors = healthKit.todayFloors
        todayCaloriesBurned = healthKit.todayCaloriesBurned
        todayActiveMinutes = healthKit.todayActiveMinutes
        if weeklySteps.count >= 7 {
            weeklySteps[6] = todaySteps
        }
    }
    
    // MARK: - AI Activity Insight (Grok-powered)
    func generateAIActivityInsight() async {
        isLoadingInsight = true
        let yesterdaySteps = weeklySteps.count >= 2 ? weeklySteps[weeklySteps.count - 2] : 0
        do {
            aiInsight = try await aiService.generateActivityInsight(
                steps: todaySteps,
                goal: stepTarget,
                yesterdaySteps: yesterdaySteps
            )
        } catch {
            aiInsight = stepsRemaining > 0 ?
                "You need \(stepsRemaining) more steps to reach your goal. Keep going!" :
                "Great job! You've reached your step goal today! 🎉"
        }
        isLoadingInsight = false
    }
    
    func simulateSteps(_ count: Int) {
        healthKit.simulateStepIncrease(count)
        refreshSteps()
    }
    
    // MARK: - Exercise Management
    func startExercise(_ exercise: ExerciseSession) {
        activeWorkout = exercise
        isWorkoutActive = true
        workoutTimer = 0
    }
    
    func pauseExercise() {
        isWorkoutActive = false
    }
    
    func resumeExercise() {
        isWorkoutActive = true
    }
    
    func completeExercise() {
        if let active = activeWorkout,
           let index = exercises.firstIndex(where: { $0.id == active.id }) {
            exercises[index].completed = true
            
            // Add burned calories to today's total
            todayCaloriesBurned += exercises[index].caloriesBurned
            todayActiveMinutes += exercises[index].duration
        }
        
        isWorkoutActive = false
        activeWorkout = nil
        workoutTimer = 0
    }
    
    func skipExercise(_ exercise: ExerciseSession) {
        if let index = exercises.firstIndex(where: { $0.id == exercise.id }) {
            exercises[index].completed = false
        }
    }
    
    // MARK: - Exercise Plan Generation
    func generateDailyPlan() -> [ExerciseSession] {
        // Generate exercises appropriate for elderly with arthritis
        let hour = Calendar.current.component(.hour, from: Date())
        var plan: [ExerciseSession] = []
        
        if hour < 11 || exercises.filter({ $0.completed }).isEmpty {
            plan.append(ExerciseSession(
                name: "Morning Walk",
                type: .walking,
                duration: 15,
                intensity: .low,
                caloriesBurned: 45,
                instructionsTamil: "வசதியான வேகத்தில் நடக்கவும்.",
                instructionsEnglish: "Walk at a comfortable pace. Stay on flat ground."
            ))
        }
        
        plan.append(ExerciseSession(
            name: "Seated Stretches",
            type: .stretching,
            duration: 10,
            intensity: .low,
            caloriesBurned: 20,
            instructionsTamil: "கழுத்து, தோள், கைகளுக்கு மென்மையான நீட்சி.",
            instructionsEnglish: "Gentle seated stretches for neck, shoulders, and arms."
        ))
        
        plan.append(ExerciseSession(
            name: "Evening Stroll",
            type: .walking,
            duration: 12,
            intensity: .low,
            caloriesBurned: 32,
            instructionsTamil: "இரவு உணவுக்குப் பிறகு சிறிய நடை.",
            instructionsEnglish: "Short evening walk after dinner. Aids digestion."
        ))
        
        return plan
    }
    
    // MARK: - Insights
    func generateInsights() -> [String] {
        var insights: [String] = []
        
        if weekOverWeekChange > 20 {
            insights.append("🎉 Great progress! You've walked \(Int(weekOverWeekChange))% more this week compared to last month's average.")
        }
        
        if todaySteps > stepTarget {
            insights.append("🏆 You've exceeded your step goal! Consider increasing your target to \(stepTarget + 500) steps.")
        }
        
        if completedExercises == totalExercises && totalExercises > 0 {
            insights.append("✅ All exercises completed! Your consistency is improving your joint mobility.")
        }
        
        if todayActiveMinutes < activeMinuteTarget / 2 && Calendar.current.component(.hour, from: Date()) > 15 {
            insights.append("⚠️ Only \(todayActiveMinutes) active minutes today. A 10-minute walk would help reach your goal.")
        }
        
        return insights
    }
    
    // MARK: - Health Correlations
    func getHbA1cCorrelation() -> String {
        if weeklyAverage > 3000 {
            return "Your HbA1c dropped 0.4% since you started walking 3,000+ steps/day. Walking directly impacts blood sugar control."
        }
        return "Increasing daily steps to 3,000+ can help reduce HbA1c by 0.3-0.5% over 3 months."
    }
}
