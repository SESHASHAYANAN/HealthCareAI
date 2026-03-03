import Foundation
import SwiftData

@Model
class User {
    var id: UUID
    var name: String
    var age: Int
    var gender: String
    var languageRaw: String
    var weight: Double
    var height: Double
    var roleRaw: String
    var dietTypeRaw: String
    
    // Medical Profile
    var conditionsRaw: [String]
    var allergies: [String]
    
    // Goals
    var dailyCalorieTarget: Int
    var dailyCarbLimit: Double
    var dailyProteinTarget: Double
    var dailyFatLimit: Double
    var dailyStepTarget: Int
    var dailyWaterTarget: Double
    
    // Timestamps
    var createdAt: Date
    var updatedAt: Date
    
    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .tamil }
        set { languageRaw = newValue.rawValue }
    }
    
    var role: UserRole {
        get { UserRole(rawValue: roleRaw) ?? .elderly }
        set { roleRaw = newValue.rawValue }
    }
    
    var dietType: DietType {
        get { DietType(rawValue: dietTypeRaw) ?? .vegetarian }
        set { dietTypeRaw = newValue.rawValue }
    }
    
    var conditions: [MedicalCondition] {
        get { conditionsRaw.compactMap { MedicalCondition(rawValue: $0) } }
        set { conditionsRaw = newValue.map { $0.rawValue } }
    }
    
    init(
        name: String,
        age: Int,
        gender: String = "Female",
        language: AppLanguage = .tamil,
        weight: Double = 55.0,
        height: Double = 155.0,
        role: UserRole = .elderly,
        dietType: DietType = .vegetarian,
        conditions: [MedicalCondition] = [],
        allergies: [String] = [],
        dailyCalorieTarget: Int = 1600,
        dailyCarbLimit: Double = 150.0,
        dailyProteinTarget: Double = 60.0,
        dailyFatLimit: Double = 50.0,
        dailyStepTarget: Int = 5000,
        dailyWaterTarget: Double = 2.0
    ) {
        self.id = UUID()
        self.name = name
        self.age = age
        self.gender = gender
        self.languageRaw = language.rawValue
        self.weight = weight
        self.height = height
        self.roleRaw = role.rawValue
        self.dietTypeRaw = dietType.rawValue
        self.conditionsRaw = conditions.map { $0.rawValue }
        self.allergies = allergies
        self.dailyCalorieTarget = dailyCalorieTarget
        self.dailyCarbLimit = dailyCarbLimit
        self.dailyProteinTarget = dailyProteinTarget
        self.dailyFatLimit = dailyFatLimit
        self.dailyStepTarget = dailyStepTarget
        self.dailyWaterTarget = dailyWaterTarget
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    static var sampleLakshmi: User {
        User(
            name: "Lakshmi Devi",
            age: 68,
            gender: "Female",
            language: .tamil,
            weight: 55.0,
            height: 155.0,
            role: .elderly,
            dietType: .vegetarian,
            conditions: [.diabetes, .hypertension, .arthritis, .vitaminDDeficiency],
            allergies: [],
            dailyCalorieTarget: 1600,
            dailyCarbLimit: 150.0,
            dailyProteinTarget: 60.0,
            dailyFatLimit: 50.0,
            dailyStepTarget: 5000,
            dailyWaterTarget: 2.0
        )
    }
}
