import Foundation
import SwiftData

@Model
class ActivityEntry {
    var id: UUID
    var date: Date
    var totalSteps: Int
    var distanceMeters: Double
    var floorsClimbed: Int
    var activeMinutes: Int
    var caloriesBurned: Double
    
    init(
        date: Date = Date(),
        totalSteps: Int = 0,
        distanceMeters: Double = 0,
        floorsClimbed: Int = 0,
        activeMinutes: Int = 0,
        caloriesBurned: Double = 0
    ) {
        self.id = UUID()
        self.date = date
        self.totalSteps = totalSteps
        self.distanceMeters = distanceMeters
        self.floorsClimbed = floorsClimbed
        self.activeMinutes = activeMinutes
        self.caloriesBurned = caloriesBurned
    }
    
    var stepProgress: Double {
        Double(totalSteps) / 5000.0
    }
    
    static func sampleWeek() -> [ActivityEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let stepsData = [2100, 2800, 3500, 3800, 4200, 2900, 3200]
        
        return stepsData.enumerated().map { index, steps in
            let date = calendar.date(byAdding: .day, value: -(6 - index), to: today)!
            return ActivityEntry(
                date: date,
                totalSteps: steps,
                distanceMeters: Double(steps) * 0.75,
                floorsClimbed: Int.random(in: 2...6),
                activeMinutes: steps / 150,
                caloriesBurned: Double(steps) * 0.04
            )
        }
    }
}

@Model
class ExerciseSession {
    var id: UUID
    var name: String
    var typeRaw: String
    var startTime: Date
    var endTime: Date
    var duration: Int // minutes
    var intensityRaw: String
    var caloriesBurned: Double
    var notes: String?
    var completed: Bool
    var instructionsTamil: String?
    var instructionsEnglish: String?
    
    var type: ExerciseType {
        get { ExerciseType(rawValue: typeRaw) ?? .walking }
        set { typeRaw = newValue.rawValue }
    }
    
    var intensity: ExerciseIntensity {
        get { ExerciseIntensity(rawValue: intensityRaw) ?? .low }
        set { intensityRaw = newValue.rawValue }
    }
    
    init(
        name: String,
        type: ExerciseType,
        startTime: Date = Date(),
        duration: Int = 15,
        intensity: ExerciseIntensity = .low,
        caloriesBurned: Double = 0,
        instructionsTamil: String? = nil,
        instructionsEnglish: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.typeRaw = type.rawValue
        self.startTime = startTime
        self.endTime = Calendar.current.date(byAdding: .minute, value: duration, to: startTime) ?? startTime
        self.duration = duration
        self.intensityRaw = intensity.rawValue
        self.caloriesBurned = caloriesBurned
        self.completed = false
        self.instructionsTamil = instructionsTamil
        self.instructionsEnglish = instructionsEnglish
    }
    
    static var sampleExercises: [ExerciseSession] {
        [
            ExerciseSession(
                name: "Seated Leg Lifts",
                type: .chairExercise,
                duration: 5,
                intensity: .low,
                caloriesBurned: 15,
                instructionsTamil: "நாற்காலியில் அமர்ந்து, வலது காலை மெதுவாக உயர்த்தவும். 5 நொடிகள் பிடிக்கவும்.",
                instructionsEnglish: "Sit on chair, slowly lift right leg. Hold 5 seconds. Lower. Repeat 10 times."
            ),
            ExerciseSession(
                name: "Gentle Walking",
                type: .walking,
                duration: 10,
                intensity: .low,
                caloriesBurned: 30,
                instructionsTamil: "வீட்டின் உள்ளே அல்லது தோட்டத்தில் மெதுவாக நடக்கவும்.",
                instructionsEnglish: "Walk slowly indoors or in the garden. Stop if you feel pain."
            ),
            ExerciseSession(
                name: "Arm Raises",
                type: .chairExercise,
                duration: 5,
                intensity: .low,
                caloriesBurned: 10,
                instructionsTamil: "நாற்காலியில் அமர்ந்து, இரு கைகளையும் மெதுவாக தலைக்கு மேல் உயர்த்தவும்.",
                instructionsEnglish: "Sit on chair, slowly raise both arms above head. Hold 3 seconds. Lower. Repeat 10 times."
            ),
            ExerciseSession(
                name: "Gentle Stretching",
                type: .stretching,
                duration: 5,
                intensity: .low,
                caloriesBurned: 10,
                instructionsEnglish: "Stand holding chair back. Gently stretch neck left, right, forward. Hold each 10 seconds."
            )
        ]
    }
}
