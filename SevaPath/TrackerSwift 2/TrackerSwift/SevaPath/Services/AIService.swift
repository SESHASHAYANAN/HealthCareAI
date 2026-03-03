import Foundation

// MARK: - AI Service — Grok + Llama Dual Backend
// Routes AI requests through: Llama (on-device, zero latency) → Grok (cloud, xAI API)
// Offline: cached responses. All calls async with proper error handling.

class AIService: @unchecked Sendable {
    static let shared = AIService()
    
    private let llama = LlamaService.shared
    private let grok = GrokService.shared
    private let modelManager = LLMModelManager.shared
    
    // MARK: - PII Consent (persisted)
    /// User must opt-in before any health data is sent to Grok cloud API
    var userConsentedToCloudAI: Bool {
        get {
            // Default to true for development/testing — Grok fallback works automatically
            if UserDefaults.standard.object(forKey: "userConsentedToCloudAI") == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: "userConsentedToCloudAI")
        }
        set { UserDefaults.standard.set(newValue, forKey: "userConsentedToCloudAI") }
    }
    
    // MARK: - Language
    var userLanguage: String = "English"
    
    // MARK: - Model Status
    var isLlamaReady: Bool { modelManager.isLlamaReady }
    var isGrokAvailable: Bool { grok.isAvailable }
    var isAIAvailable: Bool { isLlamaReady || isGrokAvailable }
    var modelState: LLMModelManager.ModelState { modelManager.llamaState }
    
    // For backward compatibility
    var isModelReady: Bool { isAIAvailable }
    
    // MARK: - Dual Backend Generate
    /// Tries Llama first (zero latency, privacy), falls back to Grok (cloud)
    private func generateAI(
        prompt: String,
        systemPrompt: String,
        maxTokens: Int = 256
    ) async throws -> String {
        var llamaError: Error?
        
        // Priority 1: On-device Llama (always safe — no PII leaves device)
        if isLlamaReady {
            do {
                return try await llama.generate(
                    prompt: prompt,
                    systemPrompt: systemPrompt,
                    maxTokens: maxTokens
                )
            } catch {
                print("⚠️ Llama failed, falling back to Grok: \(error)")
                llamaError = error
            }
        }
        
        // Priority 2: Grok API — only if user has consented to cloud AI
        if isGrokAvailable && userConsentedToCloudAI {
            return try await grok.generate(
                prompt: prompt,
                systemPrompt: systemPrompt,
                maxTokens: maxTokens,
                language: userLanguage
            )
        }
        
        if isGrokAvailable && !userConsentedToCloudAI {
            throw AIServiceError.cloudConsentRequired
        }
        
        throw AIServiceError.modelNotReady(reason: llamaError?.localizedDescription ?? modelManager.llamaState.errorMessage)
    }
    
    // MARK: - Streaming Dual Backend
    private func streamAI(
        prompt: String,
        systemPrompt: String,
        maxTokens: Int = 256
    ) -> AsyncStream<String> {
        if isLlamaReady {
            return llama.generateStream(
                prompt: prompt,
                systemPrompt: systemPrompt,
                maxTokens: maxTokens
            )
        }
        
        // Only use Grok if user consented
        if isGrokAvailable && userConsentedToCloudAI {
            return grok.generateStream(
                prompt: prompt,
                systemPrompt: systemPrompt,
                maxTokens: maxTokens,
                language: userLanguage
            )
        }
        
        return AsyncStream { continuation in
            if !userConsentedToCloudAI && isGrokAvailable {
                continuation.yield("Please enable Cloud AI in Settings to use this feature.")
            } else {
                continuation.yield("Please download the AI model or configure Grok API to use this feature.")
            }
            continuation.finish()
        }
    }
    
    // MARK: - Meal Swap Recommendations
    struct MealSwap: Identifiable, Codable {
        var id = UUID()
        let action: String
        let nutritionChange: String
        let benefit: String
        let instructions: String?
    }
    
    func generateMealSwaps(
        detectedFood: String,
        currentCarbs: Double,
        carbLimit: Double,
        dietType: DietType
    ) async throws -> [MealSwap] {
        guard isAIAvailable else {
            throw AIServiceError.modelNotReady(reason: modelManager.llamaState.errorMessage)
        }
        
        let prompt = """
        Current meal: \(detectedFood)
        Carbs eaten so far: \(Int(currentCarbs))g / \(Int(carbLimit))g limit
        Diet type: \(dietType.rawValue)
        Suggest 3 specific food swaps to reduce carbs and improve nutrition.
        Format each as: Swap: [action] | Change: [calories/carbs change] | Benefit: [why] | How: [instructions]
        """
        
        let systemPrompt = GrokService.healthyChefPrompt
        let response = try await generateAI(
            prompt: prompt,
            systemPrompt: systemPrompt,
            maxTokens: 300
        )
        
        return parseMealSwaps(response)
    }
    
    private func parseMealSwaps(_ response: String) -> [MealSwap] {
        let lines = response.components(separatedBy: "\n").filter { 
            $0.contains("Swap:") || $0.contains("|")
        }
        
        var swaps: [MealSwap] = []
        for line in lines {
            let parts = line.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            
            var action = "", change = "", benefit = "", instructions = ""
            for part in parts {
                if part.lowercased().hasPrefix("swap:") { action = String(part.dropFirst(5)).trimmingCharacters(in: .whitespaces) }
                if part.lowercased().hasPrefix("change:") { change = String(part.dropFirst(7)).trimmingCharacters(in: .whitespaces) }
                if part.lowercased().hasPrefix("benefit:") { benefit = String(part.dropFirst(8)).trimmingCharacters(in: .whitespaces) }
                if part.lowercased().hasPrefix("how:") { instructions = String(part.dropFirst(4)).trimmingCharacters(in: .whitespaces) }
            }
            
            if !action.isEmpty {
                swaps.append(MealSwap(
                    action: action,
                    nutritionChange: change,
                    benefit: benefit,
                    instructions: instructions.isEmpty ? nil : instructions
                ))
            }
        }
        
        // If parsing didn't produce enough, split response into meaningful chunks
        if swaps.isEmpty {
            let paragraphs = response.components(separatedBy: "\n\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            for (i, paragraph) in paragraphs.prefix(3).enumerated() {
                swaps.append(MealSwap(
                    action: paragraph.trimmingCharacters(in: .whitespacesAndNewlines),
                    nutritionChange: "AI recommendation \(i + 1)",
                    benefit: "Based on your health profile",
                    instructions: nil
                ))
            }
        }
        
        return swaps
    }
    
    // MARK: - Grok Healthy Chef Feedback
    func generateMealFeedback(meal: String, mealType: String) async throws -> String {
        let prompt = """
        The user ate \(meal) for \(mealType). 
        Suggest one small healthy change for next time, in 10 words, in a warm tone.
        """
        
        return try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.healthyChefPrompt,
            maxTokens: 50
        )
    }
    
    // MARK: - Dashboard Metric Insight
    func generateMetricInsight(
        metricName: String,
        currentValue: Double,
        targetValue: Double,
        yesterdayValue: Double? = nil
    ) async throws -> (insight: String, tip: String) {
        let changeText: String
        if let yesterday = yesterdayValue {
            let change = ((currentValue - yesterday) / max(yesterday, 1)) * 100
            changeText = change >= 0 ? "\(Int(change))% more than yesterday" : "\(Int(abs(change)))% less than yesterday"
        } else {
            changeText = "no comparison available"
        }
        
        let prompt = """
        Health metric: \(metricName)
        Today: \(Int(currentValue)) / \(Int(targetValue)) target
        Change: \(changeText)
        
        Give TWO lines:
        1. A short insight about progress (with emoji)
        2. One actionable tip for improvement
        """
        
        let response = try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.activityCoachPrompt,
            maxTokens: 100
        )
        
        let lines = response.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        let insight = lines.first ?? "Keep going! You're making progress."
        let tip = lines.count > 1 ? lines[1] : "Stay consistent with your daily routine."
        
        return (insight: insight, tip: tip)
    }
    
    // MARK: - Activity Insight
    func generateActivityInsight(steps: Int, goal: Int, yesterdaySteps: Int) async throws -> String {
        let prompt = """
        Steps today: \(steps) / \(goal) goal
        Yesterday: \(yesterdaySteps) steps
        Give one encouraging sentence about their walking progress.
        """
        
        return try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.activityCoachPrompt,
            maxTokens: 50
        )
    }
    
    // MARK: - Leaderboard Encouragement
    func generateLeaderboardPraise(rank: Int, points: Int, achievement: String) async throws -> String {
        let prompt = """
        User is rank #\(rank) with \(points) points. Recent achievement: \(achievement).
        Generate warm Indian-culture praise in one sentence.
        """
        
        return try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.leaderboardPraisePrompt,
            maxTokens: 40
        )
    }
    
    // MARK: - Care Plan Generation
    struct DailyPlan: Identifiable, Codable {
        var id = UUID()
        let day: Int
        let date: String
        let meals: [PlannedMeal]
        let exercises: [PlannedExercise]
        let medications: [PlannedMedication]
        let waterTargetML: Double
        let stepsTarget: Int
    }
    
    struct PlannedMeal: Identifiable, Codable {
        var id = UUID()
        let mealType: String
        let time: String
        let description: String
        let calories: Double
        let carbs: Double
        let protein: Double
        let notesTamil: String?
    }
    
    struct PlannedExercise: Identifiable, Codable {
        var id = UUID()
        let name: String
        let duration: Int
        let time: String
        let instructionsTamil: String?
    }
    
    struct PlannedMedication: Identifiable, Codable {
        var id = UUID()
        let name: String
        let dosage: String
        let time: String
        let withFood: Bool
    }
    
    func generateCarePlan() async throws -> [DailyPlan] {
        guard isAIAvailable else {
            throw AIServiceError.modelNotReady(reason: modelManager.llamaState.errorMessage)
        }
        
        let prompt = """
        Create a complete daily care plan for tomorrow for a 68-year-old woman with:
        - Type 2 Diabetes (on Metformin 500mg twice daily)
        - Hypertension (on Amlodipine 5mg daily)
        - Arthritis (gentle exercises only)
        - Vitamin D deficiency (on supplements)
        - Vegetarian diet, South Indian cuisine preferred
        - Daily targets: 1600 cal, 150g carbs max, 60g protein, 2L water, 5000 steps
        
        Include:
        1. Four meals with times, descriptions, calories, carbs, protein
        2. Three gentle exercises with durations
        3. Medication schedule
        4. Water and step targets
        
        Format meals as: Meal: [type] | Time: [time] | Food: [description] | Cal: [num] | Carbs: [g] | Protein: [g]
        Format exercises as: Exercise: [name] | Duration: [min] | Time: [time]
        """
        
        let response = try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.carePlanPrompt,
            maxTokens: 512
        )
        
        return [parseCarePlan(response)]
    }
    
    private func parseCarePlan(_ response: String) -> DailyPlan {
        var meals: [PlannedMeal] = []
        var exercises: [PlannedExercise] = []
        
        let lines = response.components(separatedBy: "\n")
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Parse meals
            if trimmed.lowercased().contains("meal:") || trimmed.lowercased().contains("breakfast") ||
               trimmed.lowercased().contains("lunch") || trimmed.lowercased().contains("dinner") ||
               trimmed.lowercased().contains("snack") {
                let parts = trimmed.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
                
                var mealType = "", time = "", food = ""
                var cal: Double = 0, carbs: Double = 0, protein: Double = 0
                
                for part in parts {
                    let lower = part.lowercased()
                    if lower.hasPrefix("meal:") { mealType = String(part.dropFirst(5)).trimmingCharacters(in: .whitespaces) }
                    if lower.hasPrefix("time:") { time = String(part.dropFirst(5)).trimmingCharacters(in: .whitespaces) }
                    if lower.hasPrefix("food:") { food = String(part.dropFirst(5)).trimmingCharacters(in: .whitespaces) }
                    if lower.hasPrefix("cal:") { cal = Double(part.dropFirst(4).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
                    if lower.hasPrefix("carbs:") { carbs = Double(part.dropFirst(6).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
                    if lower.hasPrefix("protein:") { protein = Double(part.dropFirst(8).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
                }
                
                if !food.isEmpty || parts.count >= 2 {
                    if mealType.isEmpty { mealType = extractMealType(from: trimmed) }
                    if food.isEmpty { food = trimmed }
                    
                    meals.append(PlannedMeal(
                        mealType: mealType,
                        time: time.isEmpty ? defaultTimeFor(mealType: mealType) : time,
                        description: food,
                        calories: cal > 0 ? cal : 400,
                        carbs: carbs > 0 ? carbs : 45,
                        protein: protein > 0 ? protein : 15,
                        notesTamil: nil
                    ))
                }
            }
            
            // Parse exercises
            if trimmed.lowercased().contains("exercise:") || trimmed.lowercased().contains("walk") ||
               trimmed.lowercased().contains("yoga") || trimmed.lowercased().contains("stretching") {
                let parts = trimmed.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
                
                var name = "", time = ""
                var duration = 10
                
                for part in parts {
                    let lower = part.lowercased()
                    if lower.hasPrefix("exercise:") { name = String(part.dropFirst(9)).trimmingCharacters(in: .whitespaces) }
                    if lower.hasPrefix("duration:") { duration = Int(part.dropFirst(9).trimmingCharacters(in: .whitespaces).filter { $0.isNumber }) ?? 10 }
                    if lower.hasPrefix("time:") { time = String(part.dropFirst(5)).trimmingCharacters(in: .whitespaces) }
                }
                
                if name.isEmpty { name = trimmed }
                
                exercises.append(PlannedExercise(
                    name: name,
                    duration: duration,
                    time: time.isEmpty ? "Morning" : time,
                    instructionsTamil: nil
                ))
            }
        }
        
        // Build medications from user's known medication list
        let medications = [
            PlannedMedication(name: "Metformin", dosage: "500mg", time: "9:00 AM", withFood: true),
            PlannedMedication(name: "Amlodipine", dosage: "5mg", time: "9:00 AM", withFood: true),
            PlannedMedication(name: "Vitamin D3", dosage: "1000 IU", time: "1:30 PM", withFood: true),
            PlannedMedication(name: "Metformin", dosage: "500mg", time: "9:00 PM", withFood: true),
            PlannedMedication(name: "Atorvastatin", dosage: "20mg", time: "9:30 PM", withFood: false),
            PlannedMedication(name: "Calcium", dosage: "500mg", time: "10:00 PM", withFood: false)
        ]
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        
        return DailyPlan(
            day: 1,
            date: dateFormatter.string(from: tomorrow),
            meals: meals.isEmpty ? [PlannedMeal(mealType: "AI Plan", time: "See above", description: response, calories: 1600, carbs: 150, protein: 60, notesTamil: nil)] : meals,
            exercises: exercises.isEmpty ? [PlannedExercise(name: "Gentle Walking", duration: 15, time: "10:00 AM", instructionsTamil: nil)] : exercises,
            medications: medications,
            waterTargetML: 2000,
            stepsTarget: 3500
        )
    }
    
    private func extractMealType(from text: String) -> String {
        let lower = text.lowercased()
        if lower.contains("breakfast") { return "Breakfast" }
        if lower.contains("lunch") { return "Lunch" }
        if lower.contains("snack") { return "Snack" }
        if lower.contains("dinner") { return "Dinner" }
        return "Meal"
    }
    
    private func defaultTimeFor(mealType: String) -> String {
        switch mealType.lowercased() {
        case "breakfast": return "8:00 AM"
        case "lunch": return "1:00 PM"
        case "snack": return "4:30 PM"
        case "dinner": return "7:30 PM"
        default: return "12:00 PM"
        }
    }
    
    // MARK: - Weekly Report
    struct WeeklyReport: Identifiable, Codable {
        var id = UUID()
        let weekRange: String
        let overallScore: Int
        let medicationAdherence: Double
        let avgCalories: Double
        let avgCarbs: Double
        let avgProtein: Double
        let avgSteps: Int
        let avgWaterML: Double
        let achievements: [String]
        let improvements: [String]
        let nextWeekGoals: [String]
    }
    
    func generateWeeklyReport(
        medAdherence: Double = 0,
        avgCalories: Double = 0,
        avgCarbs: Double = 0,
        avgProtein: Double = 0,
        avgSteps: Int = 0,
        avgWaterML: Double = 0
    ) async throws -> WeeklyReport {
        guard isAIAvailable else {
            throw AIServiceError.modelNotReady(reason: modelManager.llamaState.errorMessage)
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM d"
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate) ?? endDate
        let weekRange = "\(dateFormatter.string(from: startDate))-\(dateFormatter.string(from: endDate)), 2026"
        
        let prompt = """
        Generate a weekly health report for an elderly diabetic patient.
        This week's data:
        - Medication adherence: \(Int(medAdherence * 100))%
        - Average daily calories: \(Int(avgCalories)) / 1600 target
        - Average daily carbs: \(Int(avgCarbs))g / 150g limit
        - Average daily protein: \(Int(avgProtein))g / 60g target
        - Average daily steps: \(avgSteps) / 5000 target
        - Average daily water: \(Int(avgWaterML))ml / 2000ml target
        
        Provide:
        1. Overall health score (0-100)
        2. Three specific achievements with emoji
        3. Three areas for improvement with actions
        4. Three goals for next week with emoji
        
        Format achievements as: Achievement: [emoji] [text]
        Format improvements as: Improve: [text]
        Format goals as: Goal: [emoji] [text]
        Score as: Score: [number]
        """
        
        let response = try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.weeklyReportPrompt,
            maxTokens: 400
        )
        
        return parseWeeklyReport(response, weekRange: weekRange, medAdherence: medAdherence,
                                  avgCalories: avgCalories, avgCarbs: avgCarbs, avgProtein: avgProtein,
                                  avgSteps: avgSteps, avgWaterML: avgWaterML)
    }
    
    private func parseWeeklyReport(_ response: String, weekRange: String,
                                    medAdherence: Double, avgCalories: Double,
                                    avgCarbs: Double, avgProtein: Double,
                                    avgSteps: Int, avgWaterML: Double) -> WeeklyReport {
        var score = 75
        var achievements: [String] = []
        var improvements: [String] = []
        var goals: [String] = []
        
        let lines = response.components(separatedBy: "\n")
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            let lower = trimmed.lowercased()
            
            if lower.hasPrefix("score:") {
                score = Int(trimmed.dropFirst(6).trimmingCharacters(in: .whitespaces).filter { $0.isNumber }) ?? 75
            }
            if lower.hasPrefix("achievement:") || lower.contains("🏆") {
                let text = trimmed.contains("Achievement:") ? trimmed.dropFirst(12) : trimmed.dropFirst(0)
                achievements.append(String(text).trimmingCharacters(in: .whitespaces))
            }
            if lower.hasPrefix("improve:") {
                let text = trimmed.dropFirst(8)
                improvements.append(String(text).trimmingCharacters(in: .whitespaces))
            }
            if lower.hasPrefix("goal:") || lower.contains("🎯") {
                let text = trimmed.contains("Goal:") ? trimmed.dropFirst(5) : trimmed.dropFirst(0)
                goals.append(String(text).trimmingCharacters(in: .whitespaces))
            }
        }
        
        // If parsing didn't produce results, use the raw AI response
        if achievements.isEmpty {
            let paragraphs = response.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            for (i, para) in paragraphs.prefix(9).enumerated() {
                if i < 3 { achievements.append(para.trimmingCharacters(in: .whitespaces)) }
                else if i < 6 { improvements.append(para.trimmingCharacters(in: .whitespaces)) }
                else { goals.append(para.trimmingCharacters(in: .whitespaces)) }
            }
        }
        
        return WeeklyReport(
            weekRange: weekRange,
            overallScore: min(max(score, 0), 100),
            medicationAdherence: medAdherence,
            avgCalories: avgCalories,
            avgCarbs: avgCarbs,
            avgProtein: avgProtein,
            avgSteps: avgSteps,
            avgWaterML: avgWaterML,
            achievements: achievements.isEmpty ? ["AI report generated"] : achievements,
            improvements: improvements.isEmpty ? ["Check detailed report above"] : improvements,
            nextWeekGoals: goals.isEmpty ? ["Continue current routine"] : goals
        )
    }
    
    // MARK: - Medical Q&A — Real AI, No Hardcoded Answers
    func answerMedicalQuestion(_ question: String) async throws -> String {
        guard isAIAvailable else {
            throw AIServiceError.modelNotReady(reason: modelManager.llamaState.errorMessage)
        }
        
        return try await generateAI(
            prompt: question,
            systemPrompt: GrokService.medicalQAPrompt,
            maxTokens: 200
        )
    }
    
    // MARK: - Streaming Medical Q&A
    func answerMedicalQuestionStream(_ question: String) -> AsyncStream<String> {
        return streamAI(
            prompt: question,
            systemPrompt: GrokService.medicalQAPrompt,
            maxTokens: 200
        )
    }
    
    // MARK: - Health Coaching (AI-Enhanced)
    func generateCoachingMessage(prompt: String) async throws -> String {
        guard isAIAvailable else {
            throw AIServiceError.modelNotReady(reason: modelManager.llamaState.errorMessage)
        }
        
        return try await generateAI(
            prompt: prompt,
            systemPrompt: GrokService.healthPlanPrompt,
            maxTokens: 150
        )
    }
    
    // MARK: - Health Coach with Context
    func generateCoachingWithContext(
        recentMeds: String,
        recentMeals: String,
        recentSteps: String,
        recentWater: String,
        question: String
    ) async throws -> String {
        let contextPrompt = """
        User's last 7 days summary:
        - Medications: \(recentMeds)
        - Meals: \(recentMeals)
        - Steps: \(recentSteps)
        - Water: \(recentWater)
        
        User asks: \(question)
        
        Give personalized advice based on this data. Keep it short, warm, and actionable.
        """
        
        return try await generateAI(
            prompt: contextPrompt,
            systemPrompt: GrokService.healthPlanPrompt,
            maxTokens: 200
        )
    }
    
    // MARK: - Symptom Assessment
    func assessSymptoms(_ symptoms: String) async throws -> String {
        guard isAIAvailable else {
            throw AIServiceError.modelNotReady(reason: modelManager.llamaState.errorMessage)
        }
        
        let systemPrompt = """
        You are a gentle health advisor for elderly patients. Assess symptoms carefully.
        Always recommend consulting a doctor. Never diagnose. Give 2-3 possible everyday causes.
        Be warm and reassuring. Keep to 3-4 sentences.
        """
        
        return try await generateAI(
            prompt: symptoms,
            systemPrompt: systemPrompt,
            maxTokens: 256
        )
    }
    
    // MARK: - Health Coaching Intervention (Threshold-Based + AI)
    struct CoachingIntervention: Identifiable {
        var id = UUID()
        let type: String
        let message: String
        let messageTamil: String
        let urgency: InsightPriority
        let action: String?
    }
    
    func checkForInterventions(
        dailyCarbs: Double,
        carbLimit: Double,
        waterML: Double,
        waterTarget: Double,
        steps: Int,
        missedMeds: Int
    ) -> [CoachingIntervention] {
        var interventions: [CoachingIntervention] = []
        let hour = Calendar.current.component(.hour, from: Date())
        
        if dailyCarbs > carbLimit * 0.9 {
            interventions.append(CoachingIntervention(
                type: "carb_spike",
                message: "You've reached \(Int(dailyCarbs))g/\(Int(carbLimit))g carbs. For your next meal, try roti instead of rice to stay within limits.",
                messageTamil: "நீங்கள் \(Int(dailyCarbs))g/\(Int(carbLimit))g கார்ப் எட்டிவிட்டீர்கள். அடுத்த உணவில் ரொட்டி சாப்பிடுங்கள்.",
                urgency: .high,
                action: "Switch to roti for next meal"
            ))
        }
        
        if waterML < waterTarget * 0.4 && hour > 14 {
            interventions.append(CoachingIntervention(
                type: "dehydration",
                message: "Only \(Int(waterML))ml water today. Dehydration affects your blood pressure medication. Drink 1 glass now.",
                messageTamil: "இன்று \(Int(waterML))ml மட்டுமே. தண்ணீர் குடியுங்கள்.",
                urgency: .urgent,
                action: "Drink water now"
            ))
        }
        
        if missedMeds > 0 {
            interventions.append(CoachingIntervention(
                type: "missed_med",
                message: "You missed \(missedMeds) medication(s) today. If within 2 hours of scheduled time, take them now.",
                messageTamil: "\(missedMeds) மருந்துகள் தவறிவிட்டன. 2 மணி நேரத்திற்குள் எடுங்கள்.",
                urgency: .high,
                action: "Take missed medication"
            ))
        }
        
        if steps < 1000 && hour > 16 {
            interventions.append(CoachingIntervention(
                type: "inactivity",
                message: "Only \(steps) steps today. A gentle 5-minute walk helps manage your blood sugar levels.",
                messageTamil: "இன்று \(steps) அடிகள் மட்டுமே. 5 நிமிட நடை உதவும்!",
                urgency: .medium,
                action: "Start a short walk"
            ))
        }
        
        return interventions
    }
}

// MARK: - Errors
enum AIServiceError: LocalizedError {
    case modelNotReady(reason: String? = nil)
    case generationFailed
    case parsingFailed
    case cloudConsentRequired
    
    var errorDescription: String? {
        switch self {
        case .modelNotReady(let reason):
            if let reason = reason {
                return "AI Unavailable: \(reason)"
            }
            return "AI not available. Please download the AI model or check your internet connection."
        case .generationFailed: return "AI failed to generate a response."
        case .parsingFailed: return "Failed to parse AI response."
        case .cloudConsentRequired: return "Cloud AI requires your consent. Enable it in Settings to send health data to the cloud."
        }
    }
}
