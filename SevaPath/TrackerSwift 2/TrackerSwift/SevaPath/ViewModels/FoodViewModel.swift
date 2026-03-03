import SwiftUI
import SwiftData

@Observable
class FoodViewModel {
    // MARK: - State
    var foodEntries: [FoodEntry] = []
    var showFoodCamera = false
    var showManualEntry = false
    var showMealSwaps = false
    var mealSwaps: [AIService.MealSwap] = []
    var isLoadingSwaps = false
    var isAnalyzingPhoto = false
    var searchText = ""
    var searchResults: [NutritionItem] = []
    var selectedMealType: MealType = .lunch
    var foodDrugWarnings: [String] = []
    
    // MARK: - Meal Option Popup State
    var showMealOptionPopup = false
    var selectedMealForPopup: MealOptionPopup.MealType? = nil
    var lastChefFeedback: String = ""
    var isLoadingChefFeedback = false
    
    // MARK: - Targets
    var calorieTarget: Double = 1600
    var carbLimit: Double = 150
    var proteinTarget: Double = 60
    var fatLimit: Double = 50
    
    // MARK: - Services
    private let nutritionDB = NutritionDatabase.shared
    private let aiService = AIService.shared
    
    // MARK: - Computed
    var totalCalories: Double { foodEntries.reduce(0) { $0 + $1.totalCalories } }
    var totalCarbs: Double { foodEntries.reduce(0) { $0 + $1.totalCarbs } }
    var totalProtein: Double { foodEntries.reduce(0) { $0 + $1.totalProtein } }
    var totalFat: Double { foodEntries.reduce(0) { $0 + $1.totalFat } }
    
    var calorieProgress: Double { totalCalories / calorieTarget }
    var carbProgress: Double { totalCarbs / carbLimit }
    var proteinProgress: Double { totalProtein / proteinTarget }
    var fatProgress: Double { totalFat / fatLimit }
    
    var remainingCalories: Double { max(calorieTarget - totalCalories, 0) }
    var remainingCarbs: Double { max(carbLimit - totalCarbs, 0) }
    
    var carbStatus: NutrientStatus {
        if totalCarbs > carbLimit { return .exceeded }
        if totalCarbs > carbLimit * 0.9 { return .warning }
        if totalCarbs > carbLimit * 0.7 { return .moderate }
        return .safe
    }
    
    var proteinStatus: NutrientStatus {
        if totalProtein >= proteinTarget { return .safe }
        if totalProtein >= proteinTarget * 0.8 { return .moderate }
        return .warning
    }
    
    var mealCounts: [MealType: Int] {
        Dictionary(grouping: foodEntries, by: { $0.mealType })
            .mapValues { $0.count }
    }
    
    var todayEntries: [FoodEntry] {
        let today = Calendar.current.startOfDay(for: Date())
        return foodEntries.filter { $0.timestamp >= today }
    }
    
    var todayGlycemicLoad: String {
        // Estimate based on carb content of meals
        let avgCarbs = foodEntries.isEmpty ? 0 : totalCarbs / Double(foodEntries.count)
        if avgCarbs > 50 { return "High" }
        if avgCarbs > 30 { return "Medium" }
        return "Low"
    }
    
    enum NutrientStatus {
        case safe, moderate, warning, exceeded
        
        var color: Color {
            switch self {
            case .safe: return SevaColors.carbsSafe
            case .moderate: return SevaColors.carbsModerate
            case .warning: return SevaColors.carbsHigh
            case .exceeded: return SevaColors.missed
            }
        }
    }
    
    // MARK: - Init
    init() {
        loadSampleData()
    }
    
    func loadSampleData() {
        foodEntries = FoodEntry.sampleEntries()
    }
    
    func loadFromModelContext(_ context: ModelContext) {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let descriptor = FetchDescriptor<FoodEntry>(
            predicate: #Predicate<FoodEntry> { entry in
                entry.timestamp >= today && entry.timestamp < tomorrow
            },
            sortBy: [SortDescriptor(\.timestamp)]
        )
        foodEntries = (try? context.fetch(descriptor)) ?? FoodEntry.sampleEntries()
    }
    
    // MARK: - Food Logging
    func logFood(name: String, mealType: MealType, servings: Double = 1.0) {
        guard let item = nutritionDB.search(name).first else { return }
        
        let entry = FoodEntry(
            mealType: mealType,
            totalCalories: item.calories * servings,
            totalCarbs: item.carbs * servings,
            totalProtein: item.protein * servings,
            totalFat: item.fat * servings
        )
        
        foodEntries.append(entry)
        checkFoodDrugInteractions(food: name)
    }
    
    func logMultipleFoods(foods: [(name: String, servings: Double)], mealType: MealType) {
        var totalCal = 0.0, totalCarb = 0.0, totalProt = 0.0, totalF = 0.0
        
        for food in foods {
            if let item = nutritionDB.search(food.name).first {
                totalCal += item.calories * food.servings
                totalCarb += item.carbs * food.servings
                totalProt += item.protein * food.servings
                totalF += item.fat * food.servings
            }
        }
        
        guard totalCal > 0 else { return }
        
        let entry = FoodEntry(
            mealType: mealType,
            totalCalories: totalCal,
            totalCarbs: totalCarb,
            totalProtein: totalProt,
            totalFat: totalF
        )
        
        foodEntries.append(entry)
    }
    
    func deleteFoodEntry(_ entry: FoodEntry) {
        foodEntries.removeAll { $0.id == entry.id }
    }
    
    // MARK: - Search
    func searchFoods(_ query: String) {
        if query.count >= 2 {
            searchResults = nutritionDB.search(query)
        } else {
            searchResults = []
        }
    }
    
    func foodsByCategory(_ category: String) -> [NutritionItem] {
        nutritionDB.foodsByCategory(category)
    }
    
    var categories: [String] { nutritionDB.categories }
    
    // MARK: - AI Features
    func generateMealSwaps() async {
        isLoadingSwaps = true
        let description = "2 cups rice, 1 bowl sambar"
        
        do {
            mealSwaps = try await aiService.generateMealSwaps(
                detectedFood: description,
                currentCarbs: totalCarbs,
                carbLimit: carbLimit,
                dietType: .vegetarian
            )
        } catch {
            print("Meal swap generation failed: \(error)")
        }
        isLoadingSwaps = false
        showMealSwaps = true
    }
    
    func getDinnerSuggestion() -> String {
        if remainingCalories < 300 {
            return "Light: 1 Roti + Dal + Salad ≈ 250 cal"
        }
        if remainingCarbs < 30 {
            return "Low-carb: Grilled Paneer 100g + Raita ≈ 300 cal"
        }
        return "2 Rotis + Grilled Paneer 50g + Raita ≈ 420 cal"
    }
    
    // MARK: - Food-Drug Interactions
    func checkFoodDrugInteractions(food: String) {
        let interactions = nutritionDB.checkInteractions(
            foods: [food],
            medications: ["Metformin", "Amlodipine", "Atorvastatin"]
        )
        foodDrugWarnings = interactions.map { $0.warning }
    }
    
    // MARK: - Nutrition Insights
    func generateInsights() -> [String] {
        var insights: [String] = []
        
        if totalProtein < proteinTarget * 0.6 {
            insights.append("⚠️ Protein very low (\(Int(totalProtein))g/\(Int(proteinTarget))g). Add egg, paneer, or dal at your next meal.")
        }
        
        if totalCarbs > carbLimit * 0.9 {
            insights.append("⚠️ Approaching carb limit (\(Int(totalCarbs))g/\(Int(carbLimit))g). Choose roti over rice for remaining meals.")
        }
        
        if calorieProgress < 0.4 && Calendar.current.component(.hour, from: Date()) > 14 {
            insights.append("💡 You've eaten less than 40% of daily calories. Don't skip meals — it affects blood sugar stability.")
        }
        
        if carbStatus == .safe && proteinStatus == .safe {
            insights.append("✅ Great job! Your nutrition balance is excellent today.")
        }
        
        return insights
    }
    
    // MARK: - Grok Chef Feedback
    func getMealFeedback(meal: String, mealType: String) async {
        isLoadingChefFeedback = true
        do {
            lastChefFeedback = try await aiService.generateMealFeedback(
                meal: meal,
                mealType: mealType
            )
        } catch {
            lastChefFeedback = "Try adding a side of vegetables next time! 🥗"
        }
        isLoadingChefFeedback = false
    }
    
    // MARK: - Show Meal Popup
    func showMealPopup(for type: MealOptionPopup.MealType) {
        selectedMealForPopup = type
        showMealOptionPopup = true
    }
    
    // MARK: - Weekly Summary (deterministic)
    func weeklyCalories() -> [Double] {
        // Deterministic weekly pattern for 1600 cal target elderly diet
        let prior: [Double] = [1420, 1530, 1380, 1610, 1490, 1550]
        return prior + [totalCalories]
    }
    
    func weeklyCarbs() -> [Double] {
        // Deterministic weekly carb pattern
        let prior: [Double] = [132, 145, 128, 152, 138, 148]
        return prior + [totalCarbs]
    }
}
