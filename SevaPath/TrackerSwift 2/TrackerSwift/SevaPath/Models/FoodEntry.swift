import Foundation
import SwiftData

@Model
class FoodEntry {
    var id: UUID
    var timestamp: Date
    var mealTypeRaw: String
    var totalCalories: Double
    var totalCarbs: Double
    var totalProtein: Double
    var totalFat: Double
    var totalSodium: Double
    var photoData: Data?
    var userFollowedRecommendation: Bool?
    var notes: String?
    
    var mealType: MealType {
        get { MealType(rawValue: mealTypeRaw) ?? .lunch }
        set { mealTypeRaw = newValue.rawValue }
    }
    
    init(
        mealType: MealType,
        totalCalories: Double = 0,
        totalCarbs: Double = 0,
        totalProtein: Double = 0,
        totalFat: Double = 0,
        totalSodium: Double = 0,
        timestamp: Date = Date()
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.mealTypeRaw = mealType.rawValue
        self.totalCalories = totalCalories
        self.totalCarbs = totalCarbs
        self.totalProtein = totalProtein
        self.totalFat = totalFat
        self.totalSodium = totalSodium
    }
    
    /// Generates realistic daily food entries based on current time of day
    /// Fixed deterministic values for a 68-year-old, diabetic, South Indian vegetarian, 1600 cal target
    static func sampleEntries() -> [FoodEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let hour = calendar.component(.hour, from: Date())
        
        var entries: [FoodEntry] = []
        
        // Breakfast (Idli + Sambar): appears after 8 AM
        if hour >= 8 {
            entries.append(FoodEntry(
                mealType: .breakfast,
                totalCalories: 350,
                totalCarbs: 45,
                totalProtein: 16,
                totalFat: 11,
                timestamp: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: today)!
            ))
        }
        
        // Lunch (Rice + Sambar + Rasam): appears after 1 PM
        if hour >= 13 {
            entries.append(FoodEntry(
                mealType: .lunch,
                totalCalories: 580,
                totalCarbs: 68,
                totalProtein: 22,
                totalFat: 16,
                timestamp: calendar.date(bySettingHour: 12, minute: 30, second: 0, of: today)!
            ))
        }
        
        // Snack (Tea + Biscuits): appears after 4:30 PM
        if hour >= 16 {
            entries.append(FoodEntry(
                mealType: .snack,
                totalCalories: 160,
                totalCarbs: 22,
                totalProtein: 5,
                totalFat: 7,
                timestamp: calendar.date(bySettingHour: 16, minute: 15, second: 0, of: today)!
            ))
        }
        
        // Dinner (Roti + Sabji + Dal): appears after 8 PM
        if hour >= 20 {
            entries.append(FoodEntry(
                mealType: .dinner,
                totalCalories: 420,
                totalCarbs: 48,
                totalProtein: 22,
                totalFat: 14,
                timestamp: calendar.date(bySettingHour: 19, minute: 30, second: 0, of: today)!
            ))
        }
        
        return entries
    }
}

@Model
class DetectedFood {
    var id: UUID
    var name: String
    var nameLocal: String
    var portion: String
    var portionGrams: Double
    var calories: Double
    var carbs: Double
    var protein: Double
    var fat: Double
    
    init(
        name: String,
        nameLocal: String = "",
        portion: String,
        portionGrams: Double,
        calories: Double,
        carbs: Double,
        protein: Double,
        fat: Double
    ) {
        self.id = UUID()
        self.name = name
        self.nameLocal = nameLocal
        self.portion = portion
        self.portionGrams = portionGrams
        self.calories = calories
        self.carbs = carbs
        self.protein = protein
        self.fat = fat
    }
}
