import SwiftUI

@Observable
class OnboardingViewModel {
    // MARK: - State
    var currentStep: OnboardingStep = .welcome
    var isComplete = false
    
    // MARK: - User Profile Data
    var name = ""
    var age = 65
    var gender = "Female"
    var selectedLanguage: AppLanguage = .tamil
    var selectedRole: UserRole = .elderly
    var selectedDiet: DietType = .vegetarian
    var weight: Double = 55
    var height: Double = 155
    
    // MARK: - Conditions
    var selectedConditions: Set<MedicalCondition> = []
    var allergies: [String] = []
    var allergyInput = ""
    
    // MARK: - Medications (Quick Add)
    var commonMedications: [QuickMedication] = QuickMedication.commonForElderly
    var selectedMedications: Set<String> = []
    var customMedicationName = ""
    
    // MARK: - Goals
    var stepTarget: Int = 5000
    var waterTarget: Double = 2000
    var calorieTarget: Int = 1600
    var carbLimit: Double = 150
    
    // MARK: - Permissions
    var healthKitGranted = false
    var notificationsGranted = false
    var cameraGranted = false
    
    // MARK: - Onboarding Steps
    enum OnboardingStep: Int, CaseIterable {
        case welcome = 0
        case language = 1
        case profile = 2
        case conditions = 3
        case medications = 4
        case goals = 5
        case permissions = 6
        case complete = 7
        
        var title: String {
            switch self {
            case .welcome: return "Welcome"
            case .language: return "Language"
            case .profile: return "Your Profile"
            case .conditions: return "Health Conditions"
            case .medications: return "Medications"
            case .goals: return "Daily Goals"
            case .permissions: return "Permissions"
            case .complete: return "All Set!"
            }
        }
        
        var subtitle: String {
            switch self {
            case .welcome: return "Your health companion"
            case .language: return "Choose your preferred language"
            case .profile: return "Tell us about yourself"
            case .conditions: return "Select your medical conditions"
            case .medications: return "Add your current medications"
            case .goals: return "Set your daily health targets"
            case .permissions: return "Enable features for best experience"
            case .complete: return "You're ready to start your health journey"
            }
        }
        
        var icon: String {
            switch self {
            case .welcome: return "heart.fill"
            case .language: return "globe"
            case .profile: return "person.fill"
            case .conditions: return "stethoscope"
            case .medications: return "pill.fill"
            case .goals: return "target"
            case .permissions: return "lock.open.fill"
            case .complete: return "checkmark.seal.fill"
            }
        }
    }
    
    // MARK: - Quick Medication Model
    struct QuickMedication: Identifiable {
        let id = UUID()
        let name: String
        let dosage: String
        let commonFor: [MedicalCondition]
        let emoji: String
        
        static var commonForElderly: [QuickMedication] {
            [
                QuickMedication(name: "Metformin", dosage: "500mg", commonFor: [.diabetes], emoji: "💊"),
                QuickMedication(name: "Amlodipine", dosage: "5mg", commonFor: [.hypertension], emoji: "💊"),
                QuickMedication(name: "Atorvastatin", dosage: "10mg", commonFor: [.cholesterol], emoji: "💊"),
                QuickMedication(name: "Aspirin", dosage: "75mg", commonFor: [.heartDisease], emoji: "💊"),
                QuickMedication(name: "Calcium + Vitamin D3", dosage: "500mg", commonFor: [.osteopenia, .vitaminDDeficiency], emoji: "🦴"),
                QuickMedication(name: "Thyronorm", dosage: "50mcg", commonFor: [.thyroid], emoji: "💊"),
                QuickMedication(name: "Glucosamine", dosage: "500mg", commonFor: [.arthritis], emoji: "🦵"),
                QuickMedication(name: "Insulin", dosage: "10 units", commonFor: [.diabetes], emoji: "💉"),
                QuickMedication(name: "Losartan", dosage: "50mg", commonFor: [.hypertension, .ckd], emoji: "💊"),
                QuickMedication(name: "Omeprazole", dosage: "20mg", commonFor: [], emoji: "💊"),
            ]
        }
    }
    
    // MARK: - Computed
    var progress: Double {
        Double(currentStep.rawValue) / Double(OnboardingStep.allCases.count - 1)
    }
    
    var canProceed: Bool {
        switch currentStep {
        case .welcome: return true
        case .language: return true
        case .profile: return !name.trimmingCharacters(in: .whitespaces).isEmpty && age >= 18
        case .conditions: return true // Optional
        case .medications: return true // Optional
        case .goals: return stepTarget > 0 && waterTarget > 0
        case .permissions: return true // Optional
        case .complete: return true
        }
    }
    
    var suggestedMedications: [QuickMedication] {
        if selectedConditions.isEmpty {
            return commonMedications
        }
        return commonMedications.filter { med in
            med.commonFor.isEmpty || med.commonFor.contains(where: { selectedConditions.contains($0) })
        }
    }
    
    // MARK: - Navigation
    func nextStep() {
        guard let nextIndex = OnboardingStep(rawValue: currentStep.rawValue + 1) else {
            completeOnboarding()
            return
        }
        currentStep = nextIndex
    }
    
    func previousStep() {
        guard let prevIndex = OnboardingStep(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = prevIndex
    }
    
    // MARK: - Actions
    func toggleCondition(_ condition: MedicalCondition) {
        if selectedConditions.contains(condition) {
            selectedConditions.remove(condition)
        } else {
            selectedConditions.insert(condition)
        }
    }
    
    func toggleMedication(_ name: String) {
        if selectedMedications.contains(name) {
            selectedMedications.remove(name)
        } else {
            selectedMedications.insert(name)
        }
    }
    
    func addAllergy() {
        let trimmed = allergyInput.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        allergies.append(trimmed)
        allergyInput = ""
    }
    
    func removeAllergy(_ allergy: String) {
        allergies.removeAll { $0 == allergy }
    }
    
    func addCustomMedication() {
        let trimmed = customMedicationName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        selectedMedications.insert(trimmed)
        customMedicationName = ""
    }
    
    // MARK: - Smart Goal Suggestions
    func suggestGoals() {
        // Adjust based on age and conditions
        if age >= 70 {
            stepTarget = 3000
            calorieTarget = 1400
        } else if age >= 60 {
            stepTarget = 5000
            calorieTarget = 1600
        } else {
            stepTarget = 7000
            calorieTarget = 1800
        }
        
        if selectedConditions.contains(.diabetes) {
            carbLimit = 130
        }
        if selectedConditions.contains(.ckd) {
            waterTarget = 1500
        }
    }
    
    // MARK: - Complete
    func completeOnboarding() {
        isComplete = true
    }
    
    // MARK: - Build User
    func buildUser() -> User {
        User(
            name: name,
            age: age,
            gender: gender,
            language: selectedLanguage,
            weight: weight,
            height: height,
            role: selectedRole,
            dietType: selectedDiet,
            conditions: Array(selectedConditions),
            allergies: allergies,
            dailyCalorieTarget: calorieTarget,
            dailyCarbLimit: carbLimit,
            dailyProteinTarget: 60,
            dailyFatLimit: 50,
            dailyStepTarget: stepTarget,
            dailyWaterTarget: waterTarget / 1000 // Convert ml to liters
        )
    }
}
