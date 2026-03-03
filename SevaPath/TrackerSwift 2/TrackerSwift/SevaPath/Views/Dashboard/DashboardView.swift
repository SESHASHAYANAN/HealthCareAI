import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Hero Header
                    heroHeader
                    
                    // MARK: - Module Score Cards (Tappable)
                    moduleScores
                    
                    // MARK: - Priority Alerts
                    priorityAlerts
                    
                    // MARK: - Today at a Glance
                    todayGlance
                    
                    // MARK: - AI Insights
                    aiInsightsSection
                    
                    // MARK: - Quick Actions
                    quickActionsRow
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .onAppear { viewModel.updateGreeting() }
            .sheet(isPresented: $viewModel.showMetricSheet) {
                MetricSummarySheet(
                    metricType: viewModel.selectedMetricType,
                    currentValue: viewModel.selectedMetricValue,
                    targetValue: viewModel.selectedMetricTarget,
                    yesterdayValue: viewModel.selectedMetricYesterday
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
    }
    
    // MARK: - Hero Header
    private var heroHeader: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                HealthScoreRing(
                    score: viewModel.overallScore,
                    label: "Health",
                    color: SevaColors.medication,
                    size: 100
                )
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.greeting)
                        .font(SevaTypography.caregiverTitle)
                        .foregroundColor(.white)
                    
                    Text("Your health score is \(viewModel.overallScore)/100")
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.textSecondary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12))
                        Text("+3 from last week")
                            .font(SevaTypography.caregiverCaption)
                    }
                    .foregroundColor(SevaColors.taken)
                }
            }
            
            // Mini streak badges
            HStack(spacing: 16) {
                StreakBadge(emoji: "💊", value: "\(viewModel.currentStreak.medication)-day", label: "Med Streak")
                StreakBadge(emoji: "🔥", value: "\(viewModel.currentStreak.walking)-day", label: "Walk Streak")
                StreakBadge(emoji: "💧", value: "\(viewModel.currentStreak.water)-day", label: "Water Goal")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#1A332A"), Color(hex: "#162437")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(SevaColors.medication.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Module Score Cards (Tappable for metric summaries)
    private var moduleScores: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricCard(
                icon: "pill.fill",
                title: "Medication",
                value: "\(Int(viewModel.medAdherence * 100))%",
                target: "100%",
                progress: viewModel.medAdherence,
                color: SevaColors.medication,
                status: viewModel.medAdherence > 0.85 ? .good : .warning
            )
            .onTapGesture { viewModel.showMetricDetail(.medication) }
            
            MetricCard(
                icon: "fork.knife",
                title: "Nutrition",
                value: "\(Int(viewModel.nutritionScore * 100))%",
                target: "100%",
                progress: viewModel.nutritionScore,
                color: SevaColors.nutrition,
                status: viewModel.nutritionScore > 0.8 ? .good : .warning
            )
            .onTapGesture { viewModel.showMetricDetail(.meals) }
            
            MetricCard(
                icon: "figure.walk",
                title: "Activity",
                value: "\(viewModel.activityVM?.todaySteps ?? 3200)",
                target: "\(viewModel.activityVM?.stepGoal ?? 5000) steps",
                progress: viewModel.activityScore,
                color: SevaColors.activity,
                status: viewModel.activityScore > 0.8 ? .good : .normal
            )
            .onTapGesture { viewModel.showMetricDetail(.steps) }
            
            MetricCard(
                icon: "drop.fill",
                title: "Hydration",
                value: String(format: "%.1fL", (viewModel.hydrationVM?.totalWater ?? 1500) / 1000),
                target: String(format: "%.1fL", (viewModel.hydrationVM?.waterTarget ?? 2000) / 1000),
                progress: viewModel.hydrationScore,
                color: SevaColors.hydration,
                status: viewModel.hydrationScore > 0.8 ? .good : .warning
            )
            .onTapGesture { viewModel.showMetricDetail(.water) }
        }
    }
    
    // MARK: - Priority Alerts
    private var priorityAlerts: some View {
        let urgentInsights = viewModel.insights.filter { $0.priority == .high || $0.priority == .urgent }
        
        return Group {
            if !urgentInsights.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Priority Alerts", icon: "exclamationmark.shield.fill")
                    
                    ForEach(urgentInsights.prefix(2)) { insight in
                        AlertBanner(
                            message: insight.descriptionText,
                            priority: insight.priority,
                            action: insight.recommendedAction != nil ? "Act" : nil,
                            onAction: insight.recommendedAction != nil ? {} : nil
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Today at a Glance
    private var todayGlance: some View {
        let summary = viewModel.todaySummary
        return VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today at a Glance", icon: "sun.max.fill")
            
            VStack(spacing: 12) {
                GlanceRow(icon: "pill.fill", color: SevaColors.medication,
                          title: "Medications", detail: "\(summary.medsTaken)/\(summary.medsTotal) taken • Next: \(summary.nextMed) at \(summary.nextMedTime)")
                
                GlanceRow(icon: "fork.knife", color: SevaColors.nutrition,
                          title: "Nutrition", detail: "\(summary.calories)/\(summary.calorieTarget) cal • \(summary.proteinNote)")
                
                GlanceRow(icon: "figure.walk", color: SevaColors.activity,
                          title: "Activity", detail: "\(summary.steps) steps • \(summary.activeMinutes) min active")
                
                GlanceRow(icon: "drop.fill", color: SevaColors.hydration,
                          title: "Hydration", detail: "\(summary.waterML)/\(summary.waterTarget) ml • \(summary.glassCount) glasses")
            }
            .sevaCard()
        }
    }
    
    // MARK: - AI Insights
    private var aiInsightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "AI Health Insights", icon: "brain.head.profile")
            
            ForEach(viewModel.insights.filter { $0.priority == .low || $0.priority == .medium }.prefix(3)) { insight in
                InsightRow(insight: insight)
            }
        }
    }
    
    // MARK: - Quick Actions
    private var quickActionsRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick Actions", icon: "bolt.fill")
            
            HStack(spacing: 12) {
                QuickActionButton(icon: "mic.fill", label: "Voice Log", color: SevaColors.medication) {}
                QuickActionButton(icon: "camera.fill", label: "Snap Food", color: SevaColors.nutrition) {}
                QuickActionButton(icon: "drop.fill", label: "Log Water", color: SevaColors.hydration) {}
                QuickActionButton(icon: "doc.viewfinder", label: "Scan Report", color: SevaColors.records) {}
            }
        }
    }
}

// MARK: - Streak Badge
struct StreakBadge: View {
    let emoji: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(emoji)
                .font(.system(size: 20))
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(SevaColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Glance Row
struct GlanceRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundColor(SevaColors.textSecondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Insight Row
struct InsightRow: View {
    let insight: HealthInsight
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.actionable ? "lightbulb.fill" : "sparkles")
                .font(.system(size: 16))
                .foregroundColor(SevaColors.gamification)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(insight.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(insight.descriptionText)
                    .font(.system(size: 14))
                    .foregroundColor(SevaColors.textSecondary)
                    .lineLimit(3)
                
                if let action = insight.recommendedAction {
                    Text("→ \(action)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(SevaColors.activity)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(SevaColors.cardBackground)
        )
    }
}
