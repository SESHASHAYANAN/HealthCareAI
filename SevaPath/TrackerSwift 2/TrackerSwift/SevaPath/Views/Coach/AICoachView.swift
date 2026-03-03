import SwiftUI

struct AICoachView: View {
    @State private var isGeneratingPlan = false
    @State private var isGeneratingReport = false
    @State private var carePlan: [AIService.DailyPlan] = []
    @State private var weeklyReport: AIService.WeeklyReport? = nil
    @State private var questionText = ""
    @State private var aiResponse = ""
    @State private var interventions: [AIService.CoachingIntervention] = []
    @State private var selectedTab = 0
    @State private var showModelDownload = false
    @State private var aiError: String? = nil
    @State private var modelManager = LLMModelManager.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: - Model Status Banner
                if !modelManager.isLlamaReady {
                    modelStatusBanner
                }
                
                // MARK: - Tab Selector
                coachTabs
                
                // Error display
                if let error = aiError {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(SevaColors.missed)
                        Text(error)
                            .font(.system(size: 14))
                            .foregroundColor(SevaColors.missed)
                    }
                    .padding(12)
                    .background(SevaColors.missed.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                
                switch selectedTab {
                case 0:
                    coachingView
                case 1:
                    carePlanView
                case 2:
                    reportView
                default:
                    qaView
                }
            }
            .padding()
        }
        .background(SevaColors.background)
        .navigationTitle("AI Health Coach")
        .sheet(isPresented: $showModelDownload) {
            AIModelDownloadView()
        }
        .onAppear {
            checkInterventions()
        }
    }
    
    // MARK: - Tab Selector
    private var coachTabs: some View {
        HStack(spacing: 4) {
            CoachTab(title: "Coaching", icon: "brain", isSelected: selectedTab == 0) { selectedTab = 0 }
            CoachTab(title: "Care Plan", icon: "list.clipboard", isSelected: selectedTab == 1) { selectedTab = 1 }
            CoachTab(title: "Report", icon: "chart.bar", isSelected: selectedTab == 2) { selectedTab = 2 }
            CoachTab(title: "Ask AI", icon: "questionmark.bubble", isSelected: selectedTab == 3) { selectedTab = 3 }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(SevaColors.surfaceElevated)
        )
    }
    
    // MARK: - Real-Time Coaching
    private var coachingView: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Real-Time Coaching", icon: "brain.head.profile")
            
            if interventions.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 28))
                        .foregroundColor(SevaColors.taken)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("All Good! 🎉")
                            .font(SevaTypography.caregiverHeading)
                            .foregroundColor(.white)
                        Text("No interventions needed right now. Keep up the great work!")
                            .font(SevaTypography.caregiverBody)
                            .foregroundColor(SevaColors.textSecondary)
                    }
                }
                .sevaCard()
            } else {
                ForEach(interventions) { intervention in
                    AlertBanner(
                        message: intervention.message,
                        priority: intervention.urgency,
                        action: intervention.action,
                        onAction: intervention.action != nil ? {} : nil
                    )
                }
            }
            
            // Health correlations
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Health Correlations", icon: "chart.line.uptrend.xyaxis")
                
                CoachCorrelationCard(
                    title: "HbA1c ↔ Steps",
                    finding: "Your HbA1c dropped 0.4% since you started walking 3,000+ steps/day. Walking directly impacts blood sugar control.",
                    emoji: "📈",
                    color: SevaColors.taken
                )
                
                CoachCorrelationCard(
                    title: "Hydration ↔ BP",
                    finding: "Days with 1.5L+ water show 8% lower evening BP readings. Dehydration makes Amlodipine less effective.",
                    emoji: "💧",
                    color: SevaColors.hydration
                )
            }
        }
    }
    
    // MARK: - Care Plan
    private var carePlanView: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Personalized Care Plan", icon: "list.clipboard.fill")
            
            if carePlan.isEmpty {
                Button {
                    guard modelManager.isLlamaReady else { showModelDownload = true; return }
                    Task {
                        isGeneratingPlan = true
                        aiError = nil
                        do {
                            carePlan = try await AIService.shared.generateCarePlan()
                        } catch {
                            aiError = error.localizedDescription
                        }
                        isGeneratingPlan = false
                    }
                } label: {
                    HStack {
                        if isGeneratingPlan {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "sparkles")
                        }
                        Text(isGeneratingPlan ? "Generating plan..." : "Generate Tomorrow's Plan")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(
                        LinearGradient(
                            colors: [SevaColors.coach, SevaColors.coach.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                }
            } else {
                ForEach(carePlan) { plan in
                    VStack(alignment: .leading, spacing: 14) {
                        Text("📋 \(plan.date)")
                            .font(SevaTypography.caregiverTitle)
                            .foregroundColor(.white)
                        
                        // Meals
                        Text("🍽️ Meals")
                            .font(SevaTypography.sectionHeader)
                            .foregroundColor(SevaColors.nutrition)
                        
                        ForEach(plan.meals) { meal in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(meal.mealType) • \(meal.time)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text(meal.description)
                                        .font(.system(size: 13))
                                        .foregroundColor(SevaColors.textSecondary)
                                    if let tamil = meal.notesTamil {
                                        Text(tamil)
                                            .font(.system(size: 12))
                                            .foregroundColor(SevaColors.textTertiary)
                                    }
                                }
                                Spacer()
                                Text("\(Int(meal.calories)) cal")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(SevaColors.nutrition)
                            }
                            .padding(10)
                            .background(SevaColors.surfaceElevated)
                            .cornerRadius(10)
                        }
                        
                        // Exercises
                        Text("🏃 Exercises")
                            .font(SevaTypography.sectionHeader)
                            .foregroundColor(SevaColors.activity)
                        
                        ForEach(plan.exercises) { exercise in
                            HStack {
                                Text("\(exercise.name) • \(exercise.time)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(exercise.duration) min")
                                    .font(.system(size: 13))
                                    .foregroundColor(SevaColors.activity)
                            }
                            .padding(8)
                            .background(SevaColors.surfaceElevated)
                            .cornerRadius(8)
                        }
                        
                        // Summary
                        HStack {
                            Label("🎯 \(plan.stepsTarget) steps", systemImage: "figure.walk")
                            Spacer()
                            Label("💧 \(Int(plan.waterTargetML))ml water", systemImage: "drop")
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(SevaColors.textSecondary)
                    }
                    .sevaCard()
                }
            }
        }
    }
    
    // MARK: - Weekly Report
    private var reportView: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Weekly AI Report", icon: "chart.bar.fill")
            
            if weeklyReport == nil {
                Button {
                    guard modelManager.isLlamaReady else { showModelDownload = true; return }
                    Task {
                        isGeneratingReport = true
                        aiError = nil
                        do {
                            weeklyReport = try await AIService.shared.generateWeeklyReport()
                        } catch {
                            aiError = error.localizedDescription
                        }
                        isGeneratingReport = false
                    }
                } label: {
                    HStack {
                        if isGeneratingReport {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "chart.bar.doc.horizontal")
                        }
                        Text(isGeneratingReport ? "Analyzing data..." : "Generate Weekly Report")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(SevaColors.records)
                    .cornerRadius(16)
                }
            } else if let report = weeklyReport {
                // Score header
                HStack {
                    HealthScoreRing(score: report.overallScore, label: "Weekly", color: SevaColors.medication, size: 80)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(report.weekRange)
                            .font(SevaTypography.caregiverHeading)
                            .foregroundColor(.white)
                        Text("Overall Score: \(report.overallScore)/100")
                            .font(SevaTypography.caregiverBody)
                            .foregroundColor(SevaColors.textSecondary)
                    }
                }
                .sevaCard()
                
                // Achievements
                VStack(alignment: .leading, spacing: 8) {
                    Text("🏆 Achievements")
                        .font(SevaTypography.sectionHeader)
                        .foregroundColor(.white)
                    
                    ForEach(report.achievements, id: \.self) { achievement in
                        Text(achievement)
                            .font(SevaTypography.caregiverBody)
                            .foregroundColor(SevaColors.taken)
                    }
                }
                .sevaCard()
                
                // Improvements
                VStack(alignment: .leading, spacing: 8) {
                    Text("📈 Areas to Improve")
                        .font(SevaTypography.sectionHeader)
                        .foregroundColor(.white)
                    
                    ForEach(report.improvements, id: \.self) { item in
                        Text("• \(item)")
                            .font(SevaTypography.caregiverBody)
                            .foregroundColor(SevaColors.warning)
                    }
                }
                .sevaCard()
                
                // Next week goals
                VStack(alignment: .leading, spacing: 8) {
                    Text("🎯 Next Week Goals")
                        .font(SevaTypography.sectionHeader)
                        .foregroundColor(.white)
                    
                    ForEach(report.nextWeekGoals, id: \.self) { goal in
                        Text(goal)
                            .font(SevaTypography.caregiverBody)
                            .foregroundColor(SevaColors.activity)
                    }
                }
                .sevaCard()
            }
        }
    }
    
    // MARK: - Q&A
    private var qaView: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Ask About Your Health", icon: "questionmark.bubble.fill")
            
            // Quick questions
            let quickQuestions = [
                "Tell me about Metformin",
                "Tell me about Amlodipine",
                "Tell me about Vitamin D",
                "What are HbA1c levels?"
            ]
            
            ForEach(quickQuestions, id: \.self) { question in
                Button {
                    guard modelManager.isLlamaReady else { showModelDownload = true; return }
                    Task {
                        questionText = question
                        aiError = nil
                        do {
                            aiResponse = try await AIService.shared.answerMedicalQuestion(question)
                        } catch {
                            aiError = error.localizedDescription
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(SevaColors.coach)
                        Text(question)
                            .font(SevaTypography.caregiverBody)
                            .foregroundColor(.white)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(SevaColors.textTertiary)
                    }
                    .padding(12)
                    .background(SevaColors.surfaceElevated)
                    .cornerRadius(12)
                }
            }
            
            // AI Response
            if !aiResponse.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "brain.head.profile")
                            .foregroundColor(SevaColors.coach)
                        Text("AI Response")
                            .font(SevaTypography.sectionHeader)
                            .foregroundColor(.white)
                    }
                    
                    Text(questionText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(SevaColors.textSecondary)
                    
                    Text(aiResponse)
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(.white)
                }
                .sevaCard()
            }
        }
    }
    
    // MARK: - Check Interventions
    private func checkInterventions() {
        interventions = AIService.shared.checkForInterventions(
            dailyCarbs: 142,
            carbLimit: 150,
            waterML: 1500,
            waterTarget: 2000,
            steps: 3200,
            missedMeds: 0
        )
    }
    
    // MARK: - Model Status Banner
    private var modelStatusBanner: some View {
        Button {
            showModelDownload = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 24))
                    .foregroundColor(SevaColors.coach)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("AI Model Required")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Text("Download Llama 3.2 (600MB) for real-time AI coaching")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(SevaColors.coach)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(SevaColors.coach.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(SevaColors.coach.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - Coach Tab
struct CoachTab: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : SevaColors.textTertiary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? SevaColors.coach : .clear)
            )
        }
    }
}

// MARK: - Coach Correlation Card
struct CoachCorrelationCard: View {
    let title: String
    let finding: String
    let emoji: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(emoji)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            Text(finding)
                .font(SevaTypography.caregiverBody)
                .foregroundColor(SevaColors.textSecondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color.opacity(0.15), lineWidth: 1)
                )
        )
    }
}
