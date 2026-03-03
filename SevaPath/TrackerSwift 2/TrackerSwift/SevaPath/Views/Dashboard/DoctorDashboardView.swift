import SwiftUI

struct DoctorDashboardView: View {
    @State private var showExportSheet = false
    @State private var selectedTimeRange = "3 Months"
    
    let timeRanges = ["1 Month", "3 Months", "6 Months", "1 Year"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Patient header
                    patientHeader
                    
                    // Executive summary
                    executiveSummary
                    
                    // Key vitals trends
                    vitalsTrends
                    
                    // Medication review
                    medicationReview
                    
                    // Nutrition analysis
                    nutritionAnalysis
                    
                    // Activity assessment
                    activityAssessment
                    
                    // AI recommendations
                    aiRecommendations
                    
                    // Red flags
                    redFlags
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("Clinical Dashboard")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showExportSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(SevaColors.records)
                    }
                }
            }
            .sheet(isPresented: $showExportSheet) {
                ExportReportSheet()
            }
        }
    }
    
    // MARK: - Patient Header
    var patientHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [SevaColors.records, SevaColors.coach],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                Text("🧓")
                    .font(.system(size: 36))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Lakshmi Devi")
                    .font(SevaTypography.elderlyHeading)
                    .foregroundColor(.white)
                
                HStack(spacing: 8) {
                    ClinicalTag(text: "68F", color: SevaColors.records)
                    ClinicalTag(text: "T2DM", color: SevaColors.missed)
                    ClinicalTag(text: "HTN", color: SevaColors.pending)
                    ClinicalTag(text: "OA", color: SevaColors.activity)
                }
                
                Text("Last visit: 15 Jan 2026 • MRN: SP-2024-001")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
        }
        .padding(16)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Executive Summary
    var executiveSummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(SevaColors.records)
                Text("Executive Summary")
                    .font(SevaTypography.caregiverHeading)
                    .foregroundColor(.white)
                Spacer()
                
                Picker("Range", selection: $selectedTimeRange) {
                    ForEach(timeRanges, id: \.self) { Text($0) }
                }
                .pickerStyle(.menu)
                .tint(SevaColors.records)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                SummaryRow(label: "Overall Compliance", value: "84%", trend: "+3%", positive: true)
                SummaryRow(label: "Medication Adherence", value: "89%", trend: "+5%", positive: true)
                SummaryRow(label: "Average Daily Steps", value: "3,200", trend: "+800", positive: true)
                SummaryRow(label: "Avg Daily Calories", value: "1,480 kcal", trend: "-120", positive: true)
                SummaryRow(label: "Avg Water Intake", value: "1.7L/day", trend: "+0.2L", positive: true)
                SummaryRow(label: "Missed Doses (7d)", value: "3", trend: "-2", positive: true)
            }
        }
        .padding(16)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Vitals Trends
    var vitalsTrends: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Lab Values Trend", icon: "chart.line.uptrend.xyaxis")
            
            VStack(spacing: 16) {
                VitalTrendCard(
                    metric: "HbA1c",
                    values: [8.2, 7.8, 7.8, 7.5],
                    dates: ["Jun", "Sep", "Dec", "Feb"],
                    unit: "%",
                    target: "< 7.0%",
                    status: .improving,
                    color: SevaColors.medication
                )
                
                VitalTrendCard(
                    metric: "LDL Cholesterol",
                    values: [156, 148, 142, 135],
                    dates: ["Jun", "Sep", "Dec", "Feb"],
                    unit: "mg/dL",
                    target: "< 100",
                    status: .improving,
                    color: SevaColors.nutrition
                )
                
                VitalTrendCard(
                    metric: "eGFR",
                    values: [72, 68, 68, 66],
                    dates: ["Jun", "Sep", "Dec", "Feb"],
                    unit: "mL/min",
                    target: "> 60",
                    status: .watchful,
                    color: SevaColors.hydration
                )
                
                VitalTrendCard(
                    metric: "Blood Pressure",
                    values: [148, 142, 138, 134],
                    dates: ["Jun", "Sep", "Dec", "Feb"],
                    unit: "mmHg (sys)",
                    target: "< 130",
                    status: .improving,
                    color: SevaColors.missed
                )
            }
        }
    }
    
    // MARK: - Medication Review
    var medicationReview: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Medication Review", icon: "pill.fill")
            
            VStack(spacing: 8) {
                MedReviewRow(name: "Metformin 500mg BD", adherence: 0.92, note: "Well tolerated. HbA1c responding.")
                MedReviewRow(name: "Amlodipine 5mg OD", adherence: 0.88, note: "BP improving. Consider dose review at 130/80.")
                MedReviewRow(name: "Atorvastatin 10mg OD", adherence: 0.85, note: "LDL trend ↓. Continue current dose.")
                MedReviewRow(name: "Calcium + D3 OD", adherence: 0.78, note: "Spacing with statins needed. Remind 2hr gap.")
                MedReviewRow(name: "Aspirin 75mg OD", adherence: 0.95, note: "Good compliance. No GI complaints.")
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Nutrition Analysis
    var nutritionAnalysis: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Nutritional Analysis", icon: "fork.knife")
            
            VStack(spacing: 12) {
                NutritionMetricRow(label: "Avg Calories", value: "1,480", target: "1,600", status: "Adequate")
                NutritionMetricRow(label: "Avg Carbs", value: "142g", target: "< 150g", status: "Borderline")
                NutritionMetricRow(label: "Avg Protein", value: "48g", target: "60g", status: "Insufficient")
                NutritionMetricRow(label: "Avg Fiber", value: "18g", target: "> 25g", status: "Low")
                NutritionMetricRow(label: "Glycemic Load", value: "Medium", target: "Low", status: "Monitor")
                
                // Clinical note
                HStack(spacing: 8) {
                    Image(systemName: "pencil.line")
                        .foregroundColor(SevaColors.coach)
                    Text("Recommend increasing protein (dal, paneer, eggs). Consider dietician referral for carb management in context of T2DM.")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(12)
                .background(SevaColors.coach.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Activity Assessment
    var activityAssessment: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Activity Assessment", icon: "figure.walk")
            
            VStack(spacing: 12) {
                HStack(spacing: 20) {
                    MiniClinicalMetric(title: "Avg Steps", value: "3,200", change: "+800", positive: true)
                    MiniClinicalMetric(title: "Active Min", value: "22/day", change: "+8", positive: true)
                    MiniClinicalMetric(title: "Exercises", value: "4/week", change: "+1", positive: true)
                }
                
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(SevaColors.activity)
                    Text("Activity level correlates with 0.4% HbA1c improvement. Encourage continuation of walking program. Fall risk: Low.")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(12)
                .background(SevaColors.activity.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - AI Recommendations
    var aiRecommendations: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "AI-Generated Insights", icon: "brain.head.profile")
            
            VStack(spacing: 10) {
                AIRecommendationCard(
                    title: "Medication Timing Optimization",
                    detail: "Data suggests taking Metformin 30 min before meals reduces post-prandial glucose spikes by ~15%. Current pattern shows inconsistent pre-meal timing.",
                    action: "Adjust medication schedule",
                    color: SevaColors.medication
                )
                AIRecommendationCard(
                    title: "Kidney Function Monitoring",
                    detail: "eGFR declining from 72 to 66 over 8 months. Rate of decline (-7.5 mL/min/year) suggests CKD Stage 3a risk. Consider Nephrology referral.",
                    action: "Order renal panel",
                    color: SevaColors.missed
                )
                AIRecommendationCard(
                    title: "Protein Supplementation",
                    detail: "Average protein intake 48g vs 60g target. Low protein + metformin may accelerate muscle loss in elderly. Sarcopenia screening recommended.",
                    action: "Dietician referral",
                    color: SevaColors.nutrition
                )
            }
        }
    }
    
    // MARK: - Red Flags
    var redFlags: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "exclamationmark.octagon.fill")
                    .foregroundColor(SevaColors.missed)
                Text("Clinical Red Flags")
                    .font(SevaTypography.caregiverHeading)
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 8) {
                RedFlagRow(flag: "eGFR declining — approaching CKD Stage 3a threshold (60 mL/min)", severity: .high)
                RedFlagRow(flag: "Calcium + Statin spacing not maintained on 22% of days", severity: .medium)
                RedFlagRow(flag: "Evening medication adherence drops to 78% vs 92% morning", severity: .medium)
                RedFlagRow(flag: "Protein consistently below target — sarcopenia risk", severity: .low)
            }
        }
    }
}

// MARK: - Supporting Views
struct ClinicalTag: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

struct SummaryRow: View {
    let label: String
    let value: String
    let trend: String
    let positive: Bool
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            Text(trend)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(positive ? SevaColors.taken : SevaColors.missed)
        }
    }
}

struct VitalTrendCard: View {
    let metric: String
    let values: [Double]
    let dates: [String]
    let unit: String
    let target: String
    let status: TrendStatus
    let color: Color
    
    enum TrendStatus: String {
        case improving = "Improving"
        case stable = "Stable"
        case watchful = "Watchful"
        case concerning = "Concerning"
        
        var statusColor: Color {
            switch self {
            case .improving: return SevaColors.taken
            case .stable: return SevaColors.pending
            case .watchful: return SevaColors.nutrition
            case .concerning: return SevaColors.missed
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(metric)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(status.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(status.statusColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(status.statusColor.opacity(0.15))
                    .clipShape(Capsule())
                
                Spacer()
                
                Text("Target: \(target)")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            // Sparkline
            HStack(spacing: 0) {
                ForEach(Array(values.enumerated()), id: \.offset) { i, val in
                    VStack(spacing: 4) {
                        Text(String(format: val < 10 ? "%.1f" : "%.0f", val))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(color)
                        
                        Text(dates[i])
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                    
                    if i < values.count - 1 {
                        Image(systemName: values[i] > values[i + 1] ? "arrow.down.right" : "arrow.up.right")
                            .font(.system(size: 11))
                            .foregroundColor(values[i] > values[i + 1] ? SevaColors.taken : SevaColors.missed)
                    }
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.06))
        )
    }
}

struct MedReviewRow: View {
    let name: String
    let adherence: Double
    let note: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                Spacer()
                Text("\(Int(adherence * 100))%")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(adherence >= 0.85 ? SevaColors.taken : SevaColors.pending)
            }
            Text(note)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(10)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct NutritionMetricRow: View {
    let label: String
    let value: String
    let target: String
    let status: String
    
    var statusColor: Color {
        switch status {
        case "Adequate": return SevaColors.taken
        case "Borderline": return SevaColors.pending
        case "Insufficient", "Low": return SevaColors.missed
        default: return SevaColors.nutrition
        }
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            Text("(\(target))")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.4))
            Text(status)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(statusColor)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(statusColor.opacity(0.15))
                .clipShape(Capsule())
        }
    }
}

struct MiniClinicalMetric: View {
    let title: String
    let value: String
    let change: String
    let positive: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            Text(change)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(positive ? SevaColors.taken : SevaColors.missed)
        }
        .frame(maxWidth: .infinity)
    }
}

struct AIRecommendationCard: View {
    let title: String
    let detail: String
    let action: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            Text(detail)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .lineLimit(3)
            
            Button {} label: {
                Text(action)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(color.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct RedFlagRow: View {
    let flag: String
    let severity: Severity
    
    enum Severity {
        case low, medium, high
        var icon: String {
            switch self {
            case .low: return "exclamationmark.circle"
            case .medium: return "exclamationmark.triangle"
            case .high: return "exclamationmark.octagon.fill"
            }
        }
        var color: Color {
            switch self {
            case .low: return SevaColors.pending
            case .medium: return SevaColors.nutrition
            case .high: return SevaColors.missed
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: severity.icon)
                .foregroundColor(severity.color)
                .frame(width: 20)
            Text(flag)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(severity.color.opacity(0.08))
        )
    }
}

// MARK: - Export Report Sheet
struct ExportReportSheet: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 60))
                    .foregroundColor(SevaColors.records)
                
                Text("Export Clinical Report")
                    .font(SevaTypography.elderlyHeading)
                    .foregroundColor(.white)
                
                Text("Generate a PDF summary for the patient's next appointment, including lab trends, medication adherence, and AI recommendations.")
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                VStack(spacing: 12) {
                    ExportOption(title: "Full Report", detail: "All modules, 3-month data", icon: "doc.richtext")
                    ExportOption(title: "Medication Summary", detail: "Adherence + interactions", icon: "pill.fill")
                    ExportOption(title: "Lab Trends Only", detail: "HbA1c, Lipids, eGFR charts", icon: "chart.line.uptrend.xyaxis")
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .padding(.top, 32)
            .background(SevaColors.background)
            .navigationTitle("Export")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ExportOption: View {
    let title: String
    let detail: String
    let icon: String
    
    var body: some View {
        Button {} label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(SevaColors.records)
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(SevaTypography.elderlyBody)
                        .foregroundColor(.white)
                    Text(detail)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Image(systemName: "arrow.down.doc.fill")
                    .foregroundColor(SevaColors.records.opacity(0.5))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(SevaColors.cardBackground)
            )
        }
    }
}
