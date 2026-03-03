import Foundation
import CoreML
import Vision

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Food Recognition Service
// Real CoreML + Vision food image classification
// No mock data. No API calls. Runs 100% on-device.

@Observable
class FoodRecognitionService: @unchecked Sendable {
    static let shared = FoodRecognitionService()
    
    // MARK: - State
    enum RecognitionState {
        case idle
        case processing
        case completed([FoodPrediction])
        case error(String)
    }
    
    struct FoodPrediction: Identifiable {
        let id = UUID()
        let name: String
        let confidence: Double
        let nutritionMatch: NutritionItem?
        let estimatedCalories: Double
        let estimatedCarbs: Double
        let estimatedProtein: Double
        let estimatedFat: Double
    }
    
    var state: RecognitionState = .idle
    var predictions: [FoodPrediction] = []
    
    // MARK: - CoreML Model
    private var foodClassifier: VNCoreMLModel?
    
    private init() {}
    
    // MARK: - Load Model
    func loadModel() async throws {
        let manager = LLMModelManager.shared
        guard manager.isFoodModelReady else {
            throw FoodRecognitionError.modelNotDownloaded
        }
        
        let modelPath = manager.foodModelPath
        let config = MLModelConfiguration()
        config.computeUnits = .cpuAndNeuralEngine
        
        nonisolated(unsafe) let unsafeConfig = config
        let mlModel = try MLModel(contentsOf: modelPath, configuration: unsafeConfig)
        foodClassifier = try VNCoreMLModel(for: mlModel)
    }
    
    // MARK: - Recognize Food from CGImage
    func recognizeFood(from cgImage: CGImage) async throws -> [FoodPrediction] {
        state = .processing
        
        // Load model if needed
        if foodClassifier == nil {
            try await loadModel()
        }
        
        guard let visionModel = foodClassifier else {
            throw FoodRecognitionError.modelNotLoaded
        }
        
        let result: [FoodPrediction] = try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: visionModel) { [weak self] request, error in
                if let error = error {
                    continuation.resume(throwing: FoodRecognitionError.visionError(error.localizedDescription))
                    return
                }
                
                guard let results = request.results as? [VNClassificationObservation] else {
                    continuation.resume(throwing: FoodRecognitionError.noResults)
                    return
                }
                
                let predictions = self?.processResults(results) ?? []
                continuation.resume(returning: predictions)
            }
            
            request.imageCropAndScaleOption = .centerCrop
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: FoodRecognitionError.visionError(error.localizedDescription))
            }
        }
        
        predictions = result
        state = .completed(result)
        return result
    }
    
    #if canImport(UIKit)
    // MARK: - Recognize Food from UIImage
    func recognizeFood(from image: UIImage) async throws -> [FoodPrediction] {
        guard let cgImage = image.cgImage else {
            throw FoodRecognitionError.invalidImage
        }
        return try await recognizeFood(from: cgImage)
    }
    #endif
    
    // MARK: - Recognize with Llama Fallback
    func recognizeFoodWithLlamaFallback(from cgImage: CGImage) async throws -> [FoodPrediction] {
        // Try Vision classifier first
        let visionPredictions = try await recognizeFood(from: cgImage)
        
        // If top confidence is too low, enhance with Llama
        if let topPrediction = visionPredictions.first, topPrediction.confidence < 0.6 {
            // Use Llama to analyze the food description
            let llama = LlamaService.shared
            if llama.isReady || LLMModelManager.shared.isLlamaReady {
                let foodNames = visionPredictions.prefix(3).map { $0.name }.joined(separator: ", ")
                let prompt = "I see food items that might be: \(foodNames). Estimate nutrition for each."
                
                let response = try await llama.generate(
                    prompt: prompt,
                    systemPrompt: LlamaService.foodRecognitionPrompt,
                    maxTokens: 256
                )
                
                // Parse Llama response and enhance predictions
                let enhanced = parseLlamaFoodResponse(response, basePredictions: visionPredictions)
                predictions = enhanced
                state = .completed(enhanced)
                return enhanced
            }
        }
        
        return visionPredictions
    }
    
    // MARK: - Process Vision Results
    private func processResults(_ observations: [VNClassificationObservation]) -> [FoodPrediction] {
        let db = NutritionDatabase.shared
        
        return observations.prefix(5).map { obs in
            let foodName = formatFoodName(obs.identifier)
            let confidence = Double(obs.confidence)
            
            // Match to nutrition database
            let match = db.search(foodName).first
            
            return FoodPrediction(
                name: foodName,
                confidence: confidence,
                nutritionMatch: match,
                estimatedCalories: match?.calories ?? estimateCalories(for: foodName),
                estimatedCarbs: match?.carbs ?? 0,
                estimatedProtein: match?.protein ?? 0,
                estimatedFat: match?.fat ?? 0
            )
        }
    }
    
    // MARK: - Format Food Name
    private func formatFoodName(_ identifier: String) -> String {
        // Convert model identifiers like "idli_sambar" to "Idli Sambar"
        identifier
            .replacingOccurrences(of: "_", with: " ")
            .split(separator: " ")
            .map { $0.prefix(1).uppercased() + $0.dropFirst().lowercased() }
            .joined(separator: " ")
    }
    
    // MARK: - Calorie Estimation (when no DB match)
    private func estimateCalories(for foodName: String) -> Double {
        // Broad category-based estimation
        let name = foodName.lowercased()
        if name.contains("rice") || name.contains("biryani") { return 350 }
        if name.contains("roti") || name.contains("chapati") || name.contains("naan") { return 120 }
        if name.contains("dosa") { return 180 }
        if name.contains("idli") { return 80 }
        if name.contains("curry") || name.contains("dal") { return 150 }
        if name.contains("salad") { return 100 }
        if name.contains("fruit") { return 80 }
        if name.contains("sweet") || name.contains("dessert") { return 300 }
        return 200 // Default estimate
    }
    
    // MARK: - Parse Llama Food Response
    private func parseLlamaFoodResponse(_ response: String, basePredictions: [FoodPrediction]) -> [FoodPrediction] {
        // Parse structured response from Llama
        // Format: "Food: [name] | Calories: [cal] | Carbs: [g] | Protein: [g] | Fat: [g]"
        var enhanced: [FoodPrediction] = []
        
        let lines = response.components(separatedBy: "\n").filter { $0.contains("Food:") || $0.contains("|") }
        
        for line in lines {
            let parts = line.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            
            var name = ""
            var calories: Double = 0
            var carbs: Double = 0
            var protein: Double = 0
            var fat: Double = 0
            
            for part in parts {
                if part.hasPrefix("Food:") { name = String(part.dropFirst(5)).trimmingCharacters(in: .whitespaces) }
                if part.hasPrefix("Calories:") { calories = Double(part.dropFirst(9).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
                if part.hasPrefix("Carbs:") { carbs = Double(part.dropFirst(6).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
                if part.hasPrefix("Protein:") { protein = Double(part.dropFirst(8).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
                if part.hasPrefix("Fat:") { fat = Double(part.dropFirst(4).trimmingCharacters(in: .whitespaces).filter { $0.isNumber || $0 == "." }) ?? 0 }
            }
            
            if !name.isEmpty {
                let match = NutritionDatabase.shared.search(name).first
                enhanced.append(FoodPrediction(
                    name: name,
                    confidence: 0.8,
                    nutritionMatch: match,
                    estimatedCalories: calories > 0 ? calories : (match?.calories ?? 200),
                    estimatedCarbs: carbs > 0 ? carbs : (match?.carbs ?? 0),
                    estimatedProtein: protein > 0 ? protein : (match?.protein ?? 0),
                    estimatedFat: fat > 0 ? fat : (match?.fat ?? 0)
                ))
            }
        }
        
        // If parsing failed, return original predictions
        return enhanced.isEmpty ? basePredictions : enhanced
    }
    
    // MARK: - Reset
    func reset() {
        state = .idle
        predictions = []
    }
}

// MARK: - Errors
enum FoodRecognitionError: LocalizedError {
    case modelNotDownloaded
    case modelNotLoaded
    case invalidImage
    case visionError(String)
    case noResults
    
    var errorDescription: String? {
        switch self {
        case .modelNotDownloaded: return "Food recognition model not downloaded."
        case .modelNotLoaded: return "Food recognition model not loaded."
        case .invalidImage: return "Invalid image provided."
        case .visionError(let msg): return "Vision error: \(msg)"
        case .noResults: return "No food items detected."
        }
    }
}
