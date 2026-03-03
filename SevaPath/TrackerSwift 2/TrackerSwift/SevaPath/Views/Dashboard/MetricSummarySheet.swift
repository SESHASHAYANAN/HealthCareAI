import SwiftUI

// MARK: - Metric Summary Sheet
// Bottom sheet pop-up for dashboard metric details
// Shows: progress vs goal, AI insight, actionable tip
// Design: rounded corners, warm colors, large text for elderly users

struct MetricSummarySheet: View {
    let metricType: MetricType
    let currentValue: Double
    let targetValue: Double
    let yesterdayValue: Double?
    
    @State private var aiInsight: String = ""
    @State private var aiTip: String = ""
    @State private var isLoadingAI: Bool = true
    
    private let l10n = LocalizationManager.shared
    
    enum MetricType: String {
        case medication = "Medication Adherence"
        case steps = "Steps"
        case water = "Water Intake"
        case meals = "Meals Logged"
        
        var icon: String {
            switch self {
            case .medication: return "pills.circle.fill"
            case .steps: return "figure.walk.circle.fill"
            case .water: return "drop.circle.fill"
            case .meals: return "fork.knife.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .medication: return SevaColors.medication
            case .steps: return SevaColors.activity
            case .water: return SevaColors.hydration
            case .meals: return SevaColors.nutrition
            }
        }
        
        var unit: String {
            switch self {
            case .medication: return "%"
            case .steps: return "steps"
            case .water: return "ml"
            case .meals: return "meals"
            }
        }
    }
    
    var progress: Double {
        guard targetValue > 0 else { return 0 }
        return min(currentValue / targetValue, 1.0)
    }
    
    var changeFromYesterday: String {
        guard let yesterday = yesterdayValue, yesterday > 0 else { return "" }
        let change = ((currentValue - yesterday) / yesterday) * 100
        if change > 0 {
            return "↑ \(Int(change))% from yesterday"
        } else if change < 0 {
            return "↓ \(Int(abs(change)))% from yesterday"
        }
        return "Same as yesterday"
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Handle indicator
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.gray.opacity(0.4))
                .frame(width: 40, height: 6)
                .padding(.top, 12)
            
            // Header with icon
            HStack(spacing: 16) {
                Image(systemName: metricType.icon)
                    .font(.system(size: 44))
                    .foregroundStyle(metricType.color)
                    .symbolEffect(.pulse, isActive: isLoadingAI)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(metricType.rawValue)
                        .font(SevaTypography.title3)
                        .fontWeight(.bold)
                    
                    Text(l10n.localized("today"))
                        .font(SevaTypography.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            .padding(.horizontal)
            
            // Progress section
            VStack(spacing: 12) {
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(metricType.color.opacity(0.2), lineWidth: 12)
                    
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(metricType.color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.0), value: progress)
                    
                    VStack(spacing: 2) {
                        Text("\(Int(currentValue))")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(metricType.color)
                        
                        Text("/ \(Int(targetValue)) \(metricType.unit)")
                            .font(SevaTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 140, height: 140)
                
                // Change from yesterday
                if !changeFromYesterday.isEmpty {
                    Text(changeFromYesterday)
                        .font(SevaTypography.subheadline)
                        .foregroundStyle(
                            changeFromYesterday.contains("↑") ? SevaColors.taken : 
                            changeFromYesterday.contains("↓") ? SevaColors.missed : .secondary
                        )
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(metricType.color.opacity(0.1))
                        )
                }
            }
            
            Divider()
                .padding(.horizontal)
            
            // AI Insight section
            VStack(alignment: .leading, spacing: 12) {
                Label {
                    Text("AI Insight")
                        .font(SevaTypography.headline)
                        .fontWeight(.semibold)
                } icon: {
                    Image(systemName: "sparkles")
                        .foregroundStyle(.yellow)
                }
                
                if isLoadingAI {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text(l10n.localized("ai_thinking"))
                            .font(SevaTypography.body)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    // Insight
                    Text(aiInsight)
                        .font(SevaTypography.body)
                        .foregroundStyle(.primary)
                        .lineSpacing(4)
                    
                    // Actionable tip
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundStyle(.orange)
                        Text(aiTip)
                            .font(SevaTypography.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.orange.opacity(0.1))
                    )
                }
            }
            .padding(.horizontal)
            
            Spacer(minLength: 20)
        }
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(SevaColors.background)
                .shadow(color: .black.opacity(0.1), radius: 20, y: -5)
        )
        .task {
            await loadAIInsight()
        }
    }
    
    // MARK: - Load AI Insight
    private func loadAIInsight() async {
        isLoadingAI = true
        do {
            let result = try await AIService.shared.generateMetricInsight(
                metricName: metricType.rawValue,
                currentValue: currentValue,
                targetValue: targetValue,
                yesterdayValue: yesterdayValue
            )
            aiInsight = result.insight
            aiTip = result.tip
        } catch {
            aiInsight = defaultInsight()
            aiTip = defaultTip()
        }
        isLoadingAI = false
    }
    
    private func defaultInsight() -> String {
        let pct = Int(progress * 100)
        return "You've reached \(pct)% of your \(metricType.rawValue.lowercased()) goal today."
    }
    
    private func defaultTip() -> String {
        switch metricType {
        case .medication: return "Set reminders for each medication time."
        case .steps: return "A short walk after lunch helps digestion and blood sugar."
        case .water: return "Keep a water bottle nearby as a visual reminder."
        case .meals: return "Log meals right after eating for better tracking."
        }
    }
}
