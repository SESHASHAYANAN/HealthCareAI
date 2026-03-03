import Foundation
import SwiftData

// MARK: - Dose Status
enum DoseStatus: String, Codable, CaseIterable {
    case pending
    case taken
    case missed
    case skipped
    
    var icon: String {
        switch self {
        case .pending: return "clock"
        case .taken: return "checkmark.circle.fill"
        case .missed: return "xmark.circle.fill"
        case .skipped: return "forward.fill"
        }
    }
}

// MARK: - Log Method
enum LogMethod: String, Codable {
    case voice
    case manual
    case caregiver
    case automatic
}

// MARK: - Medication Frequency
enum MedicationFrequency: String, Codable, CaseIterable {
    case onceDaily = "Once Daily"
    case twiceDaily = "Twice Daily"
    case thriceDaily = "Three Times Daily"
    case asNeeded = "As Needed"
    
    var timesPerDay: Int {
        switch self {
        case .onceDaily: return 1
        case .twiceDaily: return 2
        case .thriceDaily: return 3
        case .asNeeded: return 0
        }
    }
}

// MARK: - Medication Time Slot
enum MedicationTimeSlot: String, Codable, CaseIterable {
    case morning = "Morning"
    case afternoon = "Afternoon"
    case evening = "Evening"
    case night = "Night"
    case beforeBreakfast = "Before Breakfast"
    case afterBreakfast = "After Breakfast"
    case beforeLunch = "Before Lunch"
    case afterLunch = "After Lunch"
    case beforeDinner = "Before Dinner"
    case afterDinner = "After Dinner"
    
    var defaultHour: Int {
        switch self {
        case .morning, .beforeBreakfast: return 7
        case .afterBreakfast: return 9
        case .afternoon, .beforeLunch: return 12
        case .afterLunch: return 14
        case .evening, .beforeDinner: return 18
        case .night, .afterDinner: return 21
        }
    }
}

// MARK: - Meal Type
enum MealType: String, Codable, CaseIterable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
    
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "cup.and.saucer.fill"
        }
    }
    
    var emoji: String {
        switch self {
        case .breakfast: return "🌅"
        case .lunch: return "🌞"
        case .dinner: return "🌙"
        case .snack: return "☕"
        }
    }
}

// MARK: - Exercise Type
enum ExerciseType: String, Codable, CaseIterable {
    case walking = "Walking"
    case chairExercise = "Chair Exercise"
    case yoga = "Yoga"
    case cycling = "Cycling"
    case stretching = "Stretching"
    case swimming = "Swimming"
    case gardening = "Gardening"
    
    var icon: String {
        switch self {
        case .walking: return "figure.walk"
        case .chairExercise: return "figure.seated.seatbelt"
        case .yoga: return "figure.yoga"
        case .cycling: return "figure.outdoor.cycle"
        case .stretching: return "figure.flexibility"
        case .swimming: return "figure.pool.swim"
        case .gardening: return "leaf.fill"
        }
    }
}

// MARK: - Exercise Intensity
enum ExerciseIntensity: String, Codable, CaseIterable {
    case low = "Low"
    case moderate = "Moderate"
    case vigorous = "Vigorous"
    
    var color: String {
        switch self {
        case .low: return "sevaGreen"
        case .moderate: return "sevaOrange"
        case .vigorous: return "sevaRed"
        }
    }
}

// MARK: - Record Type
enum RecordType: String, Codable, CaseIterable {
    case labTest = "Lab Test"
    case imaging = "Imaging"
    case prescription = "Prescription"
    case dischargeSummary = "Discharge Summary"
    case insurance = "Insurance"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .labTest: return "testtube.2"
        case .imaging: return "xray"
        case .prescription: return "doc.text"
        case .dischargeSummary: return "doc.richtext"
        case .insurance: return "shield.checkered"
        case .other: return "folder"
        }
    }
}

// MARK: - Record Category
enum RecordCategory: String, Codable, CaseIterable {
    case general = "General"
    case bloodTest = "Blood Test"
    case lipidPanel = "Lipid Panel"
    case kidneyFunction = "Kidney Function"
    case liverFunction = "Liver Function"
    case thyroid = "Thyroid"
    case diabetes = "Diabetes"
    case xray = "X-Ray"
    case ecg = "ECG"
    case ultrasound = "Ultrasound"
    case boneDensity = "Bone Density"
    case eyeExam = "Eye Exam"
    
    var icon: String {
        switch self {
        case .general: return "folder.fill"
        case .bloodTest: return "drop.fill"
        case .lipidPanel: return "waveform.path.ecg"
        case .kidneyFunction: return "kidneys.fill"
        case .liverFunction: return "liver.fill"
        case .thyroid: return "bolt.heart.fill"
        case .diabetes: return "syringe.fill"
        case .xray: return "xray"
        case .ecg: return "heart.text.square"
        case .ultrasound: return "waveform"
        case .boneDensity: return "figure.stand"
        case .eyeExam: return "eye.fill"
        }
    }
}

// MARK: - Insight Type
enum InsightType: String, Codable, CaseIterable {
    case medicationPattern = "Medication Pattern"
    case nutritionTrend = "Nutrition Trend"
    case activityAlert = "Activity Alert"
    case hydrationWarning = "Hydration Warning"
    case healthCorrelation = "Health Correlation"
}

// MARK: - Insight Priority
enum InsightPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var color: String {
        switch self {
        case .low: return "sevaGreen"
        case .medium: return "sevaYellow"
        case .high: return "sevaOrange"
        case .urgent: return "sevaRed"
        }
    }
}

// MARK: - Achievement Type
enum AchievementType: String, Codable, CaseIterable {
    case medicationStreak = "Medication Mastery"
    case nutritionConsistency = "Nutrition Warrior"
    case activityMilestone = "Activity Star"
    case hydrationStreak = "Hydration Hero"
    
    var icon: String {
        switch self {
        case .medicationStreak: return "pill.fill"
        case .nutritionConsistency: return "fork.knife"
        case .activityMilestone: return "figure.walk"
        case .hydrationStreak: return "drop.fill"
        }
    }
}

// MARK: - Achievement Tier
enum AchievementTier: String, Codable, CaseIterable {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case diamond = "Diamond"
    
    var emoji: String {
        switch self {
        case .bronze: return "🥉"
        case .silver: return "🥈"
        case .gold: return "🥇"
        case .diamond: return "💎"
        }
    }
    
    var daysRequired: Int {
        switch self {
        case .bronze: return 7
        case .silver: return 30
        case .gold: return 90
        case .diamond: return 180
        }
    }
}

// MARK: - Medical Condition
enum MedicalCondition: String, Codable, CaseIterable {
    case diabetes = "Type 2 Diabetes"
    case hypertension = "Hypertension"
    case arthritis = "Arthritis"
    case osteopenia = "Osteopenia"
    case ckd = "Chronic Kidney Disease"
    case heartDisease = "Heart Disease"
    case asthma = "Asthma"
    case thyroid = "Thyroid Disorder"
    case vitaminDDeficiency = "Vitamin D Deficiency"
    case cholesterol = "High Cholesterol"
}

// MARK: - User Role
enum UserRole: String, Codable {
    case elderly = "Elderly"
    case caregiver = "Caregiver"
    case doctor = "Doctor"
}

// MARK: - App Language
enum AppLanguage: String, Codable, CaseIterable {
    case tamil = "Tamil"
    case hindi = "Hindi"
    case english = "English"
    case kannada = "Kannada"
    case telugu = "Telugu"
    
    var locale: String {
        switch self {
        case .tamil: return "ta-IN"
        case .hindi: return "hi-IN"
        case .english: return "en-IN"
        case .kannada: return "kn-IN"
        case .telugu: return "te-IN"
        }
    }
}

// MARK: - Container Type (Hydration)
enum ContainerType: String, Codable, CaseIterable {
    case smallGlass = "Small Glass"
    case mediumGlass = "Medium Glass"
    case largeGlass = "Large Glass"
    case waterBottle500 = "Water Bottle (500ml)"
    case waterBottle1L = "Water Bottle (1L)"
    case teaCup = "Tea Cup"
    
    var volumeML: Double {
        switch self {
        case .smallGlass: return 150
        case .mediumGlass: return 250
        case .largeGlass: return 350
        case .waterBottle500: return 500
        case .waterBottle1L: return 1000
        case .teaCup: return 150
        }
    }
    
    var icon: String {
        switch self {
        case .smallGlass, .mediumGlass, .largeGlass: return "glass.fill"
        case .waterBottle500, .waterBottle1L: return "waterbottle.fill"
        case .teaCup: return "cup.and.saucer.fill"
        }
    }
}

// MARK: - Diet Type
enum DietType: String, Codable, CaseIterable {
    case vegetarian = "Vegetarian"
    case nonVegetarian = "Non-Vegetarian"
    case vegan = "Vegan"
    case eggetarian = "Eggetarian"
}
