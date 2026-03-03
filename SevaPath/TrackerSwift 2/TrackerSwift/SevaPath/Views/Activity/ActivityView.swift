import SwiftUI

struct ActivityView: View {
    @State private var healthKit = HealthKitService.shared
    @State private var weeklySteps: [Int] = [2100, 2800, 3500, 3800, 4200, 2900, 3200]
    @State private var exercises: [ExerciseSession] = ExerciseSession.sampleExercises
    @State private var showExerciseDetail = false
    @State private var selectedExercise: ExerciseSession? = nil
    @State private var isWorkoutActive = false
    @State private var workoutTimer: Int = 0
    
    let stepTarget = 5000
    let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Today"]
    
    var stepProgress: Double {
        Double(healthKit.todaySteps) / Double(stepTarget)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Steps Overview
                    stepsOverview
                    
                    // MARK: - Activity Metrics
                    activityMetrics
                    
                    // MARK: - Weekly Steps Chart
                    weeklyChart
                    
                    // MARK: - Today's Exercises
                    exercisePlan
                    
                    // MARK: - Activity Insights
                    activityInsights
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("Activity")
        }
    }
    
    // MARK: - Steps Overview
    private var stepsOverview: some View {
        HStack(spacing: 24) {
            HealthScoreRing(
                score: healthKit.todaySteps,
                maxScore: stepTarget,
                label: "steps",
                color: SevaColors.activity,
                size: 120
            )
            
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(healthKit.todaySteps)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("/ \(stepTarget) steps")
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.textSecondary)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: stepProgress >= 1.0 ? "checkmark.circle.fill" : "arrow.up.right")
                        .foregroundColor(stepProgress >= 1.0 ? SevaColors.taken : SevaColors.activity)
                    
                    Text(stepProgress >= 1.0 ? "Goal reached! 🎉" : "\(stepTarget - healthKit.todaySteps) steps to go")
                        .font(SevaTypography.caregiverCaption)
                        .foregroundColor(stepProgress >= 1.0 ? SevaColors.taken : SevaColors.textSecondary)
                }
                
                // Simulate step button (demo)
                Button {
                    withAnimation {
                        healthKit.simulateStepIncrease(500)
                    }
                } label: {
                    Text("+500 steps (demo)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(SevaColors.activity)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(SevaColors.activity.opacity(0.15))
                        .cornerRadius(8)
                }
            }
        }
        .sevaCard()
    }
    
    // MARK: - Activity Metrics
    private var activityMetrics: some View {
        HStack(spacing: 12) {
            MiniMetric(icon: "ruler", value: String(format: "%.1f km", healthKit.todayDistance / 1000), label: "Distance", color: SevaColors.activity)
            MiniMetric(icon: "stairs", value: "\(healthKit.todayFloors)", label: "Floors", color: SevaColors.coach)
            MiniMetric(icon: "flame.fill", value: "\(Int(healthKit.todayCaloriesBurned))", label: "Burned", color: SevaColors.nutrition)
            MiniMetric(icon: "clock", value: "\(healthKit.todayActiveMinutes) min", label: "Active", color: SevaColors.medication)
        }
    }
    
    // MARK: - Weekly Steps Chart
    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "This Week", icon: "chart.bar.fill")
            
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(0..<7, id: \.self) { index in
                    VStack(spacing: 6) {
                        Text("\(weeklySteps[index])")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(SevaColors.textTertiary)
                        
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                index == 6 ?
                                LinearGradient(colors: [SevaColors.activity, SevaColors.activity.opacity(0.6)], startPoint: .top, endPoint: .bottom) :
                                LinearGradient(colors: [SevaColors.activity.opacity(0.4), SevaColors.activity.opacity(0.2)], startPoint: .top, endPoint: .bottom)
                            )
                            .frame(width: 36, height: CGFloat(weeklySteps[index]) / 50.0)
                        
                        Text(dayLabels[index])
                            .font(.system(size: 11, weight: index == 6 ? .bold : .regular))
                            .foregroundColor(index == 6 ? .white : SevaColors.textTertiary)
                    }
                }
            }
            .frame(height: 140)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(SevaColors.surfaceElevated)
            )
            
            // Step target line label
            HStack {
                Rectangle()
                    .fill(SevaColors.taken)
                    .frame(height: 1)
                Text("Target: \(stepTarget)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(SevaColors.taken)
                Rectangle()
                    .fill(SevaColors.taken)
                    .frame(height: 1)
            }
        }
    }
    
    // MARK: - Exercise Plan
    private var exercisePlan: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today's Exercise Plan", icon: "figure.strengthtraining.traditional")
            
            ForEach(exercises) { exercise in
                ExerciseRow(exercise: exercise) {
                    selectedExercise = exercise
                    showExerciseDetail = true
                }
            }
        }
        .sheet(isPresented: $showExerciseDetail) {
            if let exercise = selectedExercise {
                ExerciseDetailSheet(exercise: exercise)
                    .presentationDetents([.medium])
            }
        }
    }
    
    // MARK: - Activity Insights
    private var activityInsights: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Insights", icon: "lightbulb.fill")
            
            AlertBanner(
                message: "Great progress! You've walked 78% more this week compared to last month's average (1,800 steps/day).",
                priority: .low,
                action: nil,
                onAction: nil
            )
        }
    }
}

// MARK: - Mini Metric
struct MiniMetric: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(SevaColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(SevaColors.surfaceElevated)
        )
    }
}

// MARK: - Exercise Row
struct ExerciseRow: View {
    let exercise: ExerciseSession
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SevaColors.activity.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: exercise.type.icon)
                        .font(.system(size: 20))
                        .foregroundColor(SevaColors.activity)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        Label("\(exercise.duration) min", systemImage: "clock")
                        Label(exercise.intensity.rawValue, systemImage: "gauge.medium")
                        Label("\(Int(exercise.caloriesBurned)) cal", systemImage: "flame")
                    }
                    .font(.system(size: 12))
                    .foregroundColor(SevaColors.textSecondary)
                }
                
                Spacer()
                
                if exercise.completed {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(SevaColors.taken)
                } else {
                    Text("Start")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(SevaColors.activity)
                        .cornerRadius(16)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(SevaColors.cardBackground)
            )
        }
    }
}

// MARK: - Exercise Detail Sheet
struct ExerciseDetailSheet: View {
    let exercise: ExerciseSession
    @Environment(\.dismiss) var dismiss
    @State private var isActive = false
    @State private var timer: Int = 0
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Exercise icon
                ZStack {
                    Circle()
                        .fill(SevaColors.activity.opacity(0.15))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: exercise.type.icon)
                        .font(.system(size: 40))
                        .foregroundColor(SevaColors.activity)
                }
                
                // Timer
                Text(isActive ? "\(timer / 60):\(String(format: "%02d", timer % 60))" : "\(exercise.duration):00")
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                
                // Instructions
                if let instructions = exercise.instructionsEnglish {
                    Text(instructions)
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                if let tamil = exercise.instructionsTamil {
                    Text(tamil)
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Start/Stop button
                Button {
                    isActive.toggle()
                } label: {
                    Text(isActive ? "Pause" : "Start Exercise")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 56)
                        .background(isActive ? Color.red : SevaColors.activity)
                        .cornerRadius(28)
                }
                
                Spacer()
            }
            .padding()
            .background(SevaColors.background)
            .navigationTitle(exercise.name)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
