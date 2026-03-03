import SwiftUI
import SwiftData

@main
struct SevaPathApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            User.self,
            Medication.self,
            Dose.self,
            FoodEntry.self,
            DetectedFood.self,
            ActivityEntry.self,
            ExerciseSession.self,
            HydrationEntry.self,
            MedicalRecord.self,
            HealthInsight.self,
            Achievement.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
                    .transition(.opacity)
            } else {
                OnboardingView(isOnboardingComplete: $hasCompletedOnboarding)
                    .transition(.opacity)
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
