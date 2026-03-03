import Foundation
#if canImport(HealthKit)
import HealthKit
#endif

// MARK: - HealthKit Service
// On real device: Uses Apple HealthKit for actual step/HR/calorie data
// On Simulator/non-HealthKit: Uses Llama AI or time-based generation

@Observable
class HealthKitService: @unchecked Sendable {
    static let shared = HealthKitService()
    
    var isAuthorized = false
    var todaySteps: Int = 0
    var todayDistance: Double = 0 // meters
    var todayFloors: Int = 0
    var todayActiveMinutes: Int = 0
    var todayCaloriesBurned: Double = 0
    var latestHeartRate: Double = 0
    var isDataGenerated = false
    
    #if canImport(HealthKit)
    private let healthStore = HKHealthStore()
    private var isRealHealthKitAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    #else
    private var isRealHealthKitAvailable: Bool { false }
    #endif
    
    private let llama = LlamaService.shared
    private let modelManager = LLMModelManager.shared
    
    // MARK: - Authorization
    func requestAuthorization() async -> Bool {
        #if canImport(HealthKit)
        if isRealHealthKitAvailable {
            let typesToRead: Set<HKObjectType> = [
                HKObjectType.quantityType(forIdentifier: .stepCount)!,
                HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
                HKObjectType.quantityType(forIdentifier: .flightsClimbed)!,
                HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
                HKObjectType.quantityType(forIdentifier: .heartRate)!,
                HKObjectType.quantityType(forIdentifier: .appleExerciseTime)!
            ]
            
            do {
                try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
                await MainActor.run { isAuthorized = true }
                await fetchRealHealthData()
                return true
            } catch {
                print("HealthKit authorization error: \(error)")
                // Fall back to generated data
                await generateRealisticHealthData()
                return false
            }
        }
        #endif
        
        // Fallback: generate data for Simulator/non-HealthKit platforms
        await MainActor.run { isAuthorized = true }
        if !isDataGenerated {
            await generateRealisticHealthData()
        }
        return true
    }
    
    // MARK: - Real HealthKit Data Fetching
    #if canImport(HealthKit)
    private func fetchRealHealthData() async {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        // Fetch steps
        if let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) {
            let steps = await fetchSum(type: stepType, unit: .count(), predicate: predicate)
            await MainActor.run { todaySteps = Int(steps) }
        }
        
        // Fetch distance
        if let distType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) {
            let dist = await fetchSum(type: distType, unit: .meter(), predicate: predicate)
            await MainActor.run { todayDistance = dist }
        }
        
        // Fetch floors
        if let floorType = HKQuantityType.quantityType(forIdentifier: .flightsClimbed) {
            let floors = await fetchSum(type: floorType, unit: .count(), predicate: predicate)
            await MainActor.run { todayFloors = Int(floors) }
        }
        
        // Fetch active energy
        if let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
            let cal = await fetchSum(type: energyType, unit: .kilocalorie(), predicate: predicate)
            await MainActor.run { todayCaloriesBurned = cal }
        }
        
        // Fetch exercise time
        if let exerciseType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime) {
            let mins = await fetchSum(type: exerciseType, unit: .minute(), predicate: predicate)
            await MainActor.run { todayActiveMinutes = Int(mins) }
        }
        
        // Fetch latest heart rate
        if let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) {
            let hr = await fetchLatestSample(type: hrType, unit: HKUnit.count().unitDivided(by: .minute()))
            await MainActor.run { latestHeartRate = hr ?? 0 }
        }
        
        await MainActor.run { isDataGenerated = true }
    }
    
    private func fetchSum(type: HKQuantityType, unit: HKUnit, predicate: NSPredicate) async -> Double {
        await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                let value = stats?.sumQuantity()?.doubleValue(for: unit) ?? 0
                continuation.resume(returning: value)
            }
            healthStore.execute(query)
        }
    }
    
    private func fetchLatestSample(type: HKQuantityType, unit: HKUnit) async -> Double? {
        await withCheckedContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                if let sample = samples?.first as? HKQuantitySample {
                    continuation.resume(returning: sample.quantity.doubleValue(for: unit))
                } else {
                    continuation.resume(returning: nil)
                }
            }
            healthStore.execute(query)
        }
    }
    #endif
    
    // MARK: - AI-Generated Realistic Data (Fallback)
    func generateRealisticHealthData() async {
        let hour = Calendar.current.component(.hour, from: Date())
        
        if modelManager.isLlamaReady {
            let prompt = """
            Generate realistic health data for right now (\(hour):00) for a 68-year-old woman with:
            - Type 2 Diabetes, Hypertension, Arthritis
            - Gentle exercise only, mostly walking
            - South Indian lifestyle
            
            Respond ONLY with numbers in this exact format:
            Steps: [number based on time of day, max 5000]
            Distance: [meters, roughly steps * 0.7]
            Floors: [0-6 for the day]
            ActiveMinutes: [0-35 for the day]
            CaloriesBurned: [30-200 based on activity]
            HeartRate: [65-85 resting for elderly woman on BP meds]
            """
            
            do {
                let response = try await llama.generate(
                    prompt: prompt,
                    systemPrompt: "You are a medical data simulator. Output ONLY the requested format with realistic numbers. No explanations.",
                    maxTokens: 100
                )
                await MainActor.run { parseHealthData(response, hour: hour) }
            } catch {
                await MainActor.run { generateTimeBasedData(hour: hour) }
            }
        } else {
            await MainActor.run { generateTimeBasedData(hour: hour) }
        }
        
        await MainActor.run { isDataGenerated = true }
    }
    
    /// Parses Llama response into health metrics
    private func parseHealthData(_ response: String, hour: Int) {
        let lines = response.components(separatedBy: "\n")
        
        for line in lines {
            let parts = line.components(separatedBy: ":").map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 2 else { continue }
            
            let value = parts[1].filter { $0.isNumber || $0 == "." }
            
            switch parts[0].lowercased() {
            case let s where s.contains("step"):
                todaySteps = Int(value) ?? calculateTimeBasedSteps(hour: hour)
            case let s where s.contains("distance"):
                todayDistance = Double(value) ?? Double(todaySteps) * 0.7
            case let s where s.contains("floor"):
                todayFloors = Int(value) ?? min(hour / 4, 6)
            case let s where s.contains("active"):
                todayActiveMinutes = Int(value) ?? min(hour * 2, 35)
            case let s where s.contains("calorie"):
                todayCaloriesBurned = Double(value) ?? Double(todayActiveMinutes) * 5.5
            case let s where s.contains("heart"):
                latestHeartRate = Double(value) ?? 74.0
            default:
                break
            }
        }
        
        // Validate ranges
        todaySteps = max(0, min(todaySteps, 8000))
        todayDistance = max(0, min(todayDistance, 6000))
        todayFloors = max(0, min(todayFloors, 10))
        todayActiveMinutes = max(0, min(todayActiveMinutes, 60))
        todayCaloriesBurned = max(0, min(todayCaloriesBurned, 400))
        latestHeartRate = max(55, min(latestHeartRate, 110))
    }
    
    /// Time-aware realistic data generation (no AI needed, mathematically derived)
    private func generateTimeBasedData(hour: Int) {
        todaySteps = calculateTimeBasedSteps(hour: hour)
        todayDistance = Double(todaySteps) * 0.72
        todayFloors = min(max(hour / 5, 0), 5)
        todayActiveMinutes = min(max((hour - 7) * 3, 0), 35)
        todayCaloriesBurned = Double(todayActiveMinutes) * 5.2
        latestHeartRate = calculateTimeBasedHeartRate(hour: hour)
    }
    
    private func calculateTimeBasedSteps(hour: Int) -> Int {
        var steps = 0
        for h in 6..<min(hour + 1, 24) {
            switch h {
            case 6...7: steps += Int.random(in: 150...250)
            case 8...9: steps += Int.random(in: 400...600)
            case 10...12: steps += Int.random(in: 100...200)
            case 13...14: steps += Int.random(in: 30...80)
            case 15...17: steps += Int.random(in: 150...250)
            case 18...20: steps += Int.random(in: 100...180)
            case 21...23: steps += Int.random(in: 20...50)
            default: break
            }
        }
        return steps
    }
    
    private func calculateTimeBasedHeartRate(hour: Int) -> Double {
        switch hour {
        case 6...9: return Double.random(in: 72...78)
        case 10...13: return Double.random(in: 70...76)
        case 14...16: return Double.random(in: 66...72)
        case 17...20: return Double.random(in: 70...75)
        default: return Double.random(in: 64...70)
        }
    }
    
    // MARK: - Live Data Fetching
    func fetchTodaySteps() async -> Int {
        #if canImport(HealthKit)
        if isRealHealthKitAvailable && isAuthorized {
            await fetchRealHealthData()
            return todaySteps
        }
        #endif
        if !isDataGenerated { await generateRealisticHealthData() }
        return todaySteps
    }
    
    func fetchWeeklySteps() async -> [Int] {
        #if canImport(HealthKit)
        if isRealHealthKitAvailable && isAuthorized {
            return await fetchWeeklyStepsFromHealthKit()
        }
        #endif
        // Fallback: time-based generation
        return (0..<7).map { dayOffset in
            let dayHour = dayOffset == 6 ? Calendar.current.component(.hour, from: Date()) : 22
            var steps = 0
            for h in 6..<min(dayHour + 1, 24) {
                switch h {
                case 6...7: steps += Int.random(in: 150...250)
                case 8...9: steps += Int.random(in: 400...600)
                case 10...12: steps += Int.random(in: 100...200)
                case 13...14: steps += Int.random(in: 30...80)
                case 15...17: steps += Int.random(in: 150...250)
                case 18...20: steps += Int.random(in: 100...180)
                case 21...23: steps += Int.random(in: 20...50)
                default: break
                }
            }
            let variance = Double.random(in: 0.7...1.3)
            return Int(Double(steps) * variance)
        }
    }
    
    #if canImport(HealthKit)
    private func fetchWeeklyStepsFromHealthKit() async -> [Int] {
        let calendar = Calendar.current
        var weeklySteps: [Int] = []
        
        for dayOffset in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -(6 - dayOffset), to: Date())!
            let startOfDay = calendar.startOfDay(for: date)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
            
            if let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) {
                let steps = await fetchSum(type: stepType, unit: .count(), predicate: predicate)
                weeklySteps.append(Int(steps))
            } else {
                weeklySteps.append(0)
            }
        }
        return weeklySteps
    }
    #endif
    
    func fetchTodayDistance() async -> Double {
        if !isDataGenerated { await generateRealisticHealthData() }
        return todayDistance
    }
    
    func fetchLatestHeartRate() async -> Double? {
        if !isDataGenerated { await generateRealisticHealthData() }
        return latestHeartRate
    }
    
    // MARK: - Log Workout
    func logWorkout(type: ExerciseType, duration: Int, calories: Double) async -> Bool {
        todayActiveMinutes += duration
        todayCaloriesBurned += calories
        todaySteps += Int(Double(duration) * 45)
        todayDistance += Double(duration) * 45 * 0.72
        
        #if canImport(HealthKit)
        if isRealHealthKitAvailable {
            // In production: save workout to HealthKit
            // let workout = HKWorkout(...)
            // try await healthStore.save(workout)
        }
        #endif
        
        return true
    }
    
    // MARK: - Log Hydration
    func logWaterIntake(amountML: Double) async -> Bool {
        return true
    }
    
    // MARK: - Step Tracking (Live)
    func simulateStepIncrease(_ steps: Int) {
        todaySteps += steps
        todayDistance += Double(steps) * 0.72
        todayActiveMinutes += max(steps / 100, 1)
        todayCaloriesBurned += Double(steps) * 0.04
    }
    
    // MARK: - Refresh with Llama
    func refreshWithAI() async {
        isDataGenerated = false
        await generateRealisticHealthData()
    }
}
