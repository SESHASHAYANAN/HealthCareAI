import SwiftUI

struct HealthReportsView: View {
    @State private var selectedPeriod: ReportPeriod = .week
    @State private var selectedModule: ReportModule = .all
    @State private var showShareSheet = false
    @State private var showDetailReport = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Period selector
                    periodSelector
                    
                    // Overall health trend
                    overallTrendCard
                    
                    // Module filter
                    moduleFilter
                    
                    // Module-specific charts
                    switch selectedModule {
                    case .all:
                        allModulesSummary
                    case .medication:
                        medicationAnalytics
                    case .nutrition:
                        nutritionAnalytics
                    case .activity:
                        activityAnalytics
                    case .hydration:
                        hydrationAnalytics
                    }
                    
                    // Correlations
                    correlationsSection
                    
                    // Generate report
                    generateReportCard
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("Health Reports")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(SevaColors.records)
                    }
                }
            }
            .sheet(isPresented: $showDetailReport) {
                DetailedReportView(period: selectedPeriod)
            }
        }
    }
    
    // MARK: - Period Selector
    var periodSelector: some View {
        HStack(spacing: 0) {
            ForEach(ReportPeriod.allCases, id: \.self) { period in
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedPeriod = period }
                } label: {
                    Text(period.rawValue)
                        .font(.system(size: 15, weight: selectedPeriod == period ? .bold : .medium))
                        .foregroundColor(selectedPeriod == period ? .white : .white.opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedPeriod == period ?
                            AnyShapeStyle(SevaColors.records.opacity(0.3)) :
                            AnyShapeStyle(Color.clear)
                        )
                }
            }
        }
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Overall Trend
    var overallTrendCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Health Score Trend")
                        .font(SevaTypography.caregiverHeading)
                        .foregroundColor(.white)
                    Text(selectedPeriod.dateRange)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.5))
                }
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("84")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12))
                        Text("+6 pts")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(SevaColors.taken)
                }
            }
            
            // Mini line chart
            TrendLineChart(
                data: selectedPeriod.sampleScores,
                color: SevaColors.records,
                height: 120
            )
            
            // Score breakdown
            HStack(spacing: 0) {
                ScoreBreakdownPill(label: "Avg", value: "82", color: .white)
                ScoreBreakdownPill(label: "Best", value: "91", color: SevaColors.taken)
                ScoreBreakdownPill(label: "Lowest", value: "74", color: SevaColors.pending)
                ScoreBreakdownPill(label: "Trend", value: "↑", color: SevaColors.taken)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(SevaColors.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(SevaColors.records.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Module Filter
    var moduleFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ReportModule.allCases, id: \.self) { mod in
                    Button {
                        withAnimation(.spring(response: 0.3)) { selectedModule = mod }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: mod.icon)
                                .font(.system(size: 14))
                            Text(mod.rawValue)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(selectedModule == mod ? .white : .white.opacity(0.5))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(selectedModule == mod ? mod.color.opacity(0.3) : Color.white.opacity(0.06))
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - All Modules Summary
    var allModulesSummary: some View {
        VStack(spacing: 12) {
            ModuleReportCard(
                module: "Medication",
                icon: "pill.fill",
                score: 89,
                trend: "+5%",
                positive: true,
                color: SevaColors.medication,
                metrics: [
                    ("Adherence", "89%"),
                    ("Missed Doses", "3"),
                    ("On-time %", "82%"),
                ]
            )
            
            ModuleReportCard(
                module: "Nutrition",
                icon: "fork.knife",
                score: 82,
                trend: "+2%",
                positive: true,
                color: SevaColors.nutrition,
                metrics: [
                    ("Avg Calories", "1,480"),
                    ("Avg Carbs", "142g"),
                    ("Protein Met", "4/7 days"),
                ]
            )
            
            ModuleReportCard(
                module: "Activity",
                icon: "figure.walk",
                score: 64,
                trend: "+12%",
                positive: true,
                color: SevaColors.activity,
                metrics: [
                    ("Avg Steps", "3,200"),
                    ("Active Min", "22/day"),
                    ("Exercises", "4/week"),
                ]
            )
            
            ModuleReportCard(
                module: "Hydration",
                icon: "drop.fill",
                score: 75,
                trend: "-3%",
                positive: false,
                color: SevaColors.hydration,
                metrics: [
                    ("Avg Intake", "1.7L"),
                    ("Goal Met", "4/7 days"),
                    ("Glasses/day", "7"),
                ]
            )
        }
    }
    
    // MARK: - Medication Analytics
    var medicationAnalytics: some View {
        VStack(spacing: 14) {
            AnalyticsChartCard(
                title: "Adherence Over Time",
                data: [85, 88, 82, 90, 92, 89, 91],
                labels: ["M", "T", "W", "T", "F", "S", "S"],
                color: SevaColors.medication,
                unit: "%"
            )
            
            AnalyticsMetricGrid(metrics: [
                AnalyticsMetric(label: "Perfect Days", value: "4", icon: "star.fill", color: SevaColors.gamification),
                AnalyticsMetric(label: "Missed Doses", value: "3", icon: "xmark.circle", color: SevaColors.missed),
                AnalyticsMetric(label: "Late Doses", value: "5", icon: "clock", color: SevaColors.pending),
                AnalyticsMetric(label: "Avg Delay", value: "18m", icon: "timer", color: SevaColors.nutrition),
            ])
            
            InsightBubble(
                icon: "lightbulb.fill",
                text: "Evening medications have 78% on-time rate vs 92% morning. Consider setting a dinner-time alarm.",
                color: SevaColors.medication
            )
        }
    }
    
    // MARK: - Nutrition Analytics
    var nutritionAnalytics: some View {
        VStack(spacing: 14) {
            AnalyticsChartCard(
                title: "Calorie Intake",
                data: [1520, 1480, 1620, 1380, 1450, 1550, 1490],
                labels: ["M", "T", "W", "T", "F", "S", "S"],
                color: SevaColors.nutrition,
                unit: "kcal",
                targetLine: 1600
            )
            
            // Macro breakdown
            VStack(alignment: .leading, spacing: 10) {
                Text("Weekly Macro Average")
                    .font(SevaTypography.caregiverHeading)
                    .foregroundColor(.white)
                
                MacroBar(label: "Carbs", current: 142, target: 150, color: SevaColors.carbsSafe, unit: "g")
                MacroBar(label: "Protein", current: 48, target: 60, color: SevaColors.medication, unit: "g")
                MacroBar(label: "Fat", current: 42, target: 50, color: SevaColors.nutrition, unit: "g")
                MacroBar(label: "Fiber", current: 18, target: 25, color: SevaColors.activity, unit: "g")
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            InsightBubble(
                icon: "fork.knife",
                text: "Protein intake consistently below target. Adding 1 cup of dal or 100g paneer daily would close the gap.",
                color: SevaColors.nutrition
            )
        }
    }
    
    // MARK: - Activity Analytics
    var activityAnalytics: some View {
        VStack(spacing: 14) {
            AnalyticsChartCard(
                title: "Daily Steps",
                data: [2800, 3200, 4100, 2900, 3500, 3000, 3400],
                labels: ["M", "T", "W", "T", "F", "S", "S"],
                color: SevaColors.activity,
                unit: "steps",
                targetLine: 5000
            )
            
            AnalyticsMetricGrid(metrics: [
                AnalyticsMetric(label: "Total Steps", value: "22.9K", icon: "figure.walk", color: SevaColors.activity),
                AnalyticsMetric(label: "Avg Distance", value: "2.1km", icon: "map", color: SevaColors.hydration),
                AnalyticsMetric(label: "Exercises", value: "4", icon: "dumbbell", color: SevaColors.medication),
                AnalyticsMetric(label: "Active Min", value: "154", icon: "timer", color: SevaColors.nutrition),
            ])
            
            InsightBubble(
                icon: "chart.line.uptrend.xyaxis",
                text: "Steps increased 25% this month. Wednesday was your best day (4,100 steps) — you tend to walk more after morning temple visits.",
                color: SevaColors.activity
            )
        }
    }
    
    // MARK: - Hydration Analytics
    var hydrationAnalytics: some View {
        VStack(spacing: 14) {
            AnalyticsChartCard(
                title: "Water Intake",
                data: [1800, 1500, 2100, 1600, 1700, 2000, 1400],
                labels: ["M", "T", "W", "T", "F", "S", "S"],
                color: SevaColors.hydration,
                unit: "ml",
                targetLine: 2000
            )
            
            AnalyticsMetricGrid(metrics: [
                AnalyticsMetric(label: "Total", value: "12.1L", icon: "drop.fill", color: SevaColors.hydration),
                AnalyticsMetric(label: "Goal Met", value: "4/7", icon: "target", color: SevaColors.taken),
                AnalyticsMetric(label: "Avg/Day", value: "1.73L", icon: "chart.bar", color: SevaColors.pending),
                AnalyticsMetric(label: "Best Day", value: "Wed", icon: "star.fill", color: SevaColors.gamification),
            ])
            
            InsightBubble(
                icon: "drop.fill",
                text: "Intake drops on weekends (avg 1.5L vs 1.8L weekdays). Consider setting hourly water reminders on Saturday and Sunday.",
                color: SevaColors.hydration
            )
        }
    }
    
    // MARK: - Correlations
    var correlationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Health Correlations", icon: "arrow.triangle.branch")
            
            VStack(spacing: 10) {
                CorrelationCard(
                    from: "Steps ↑",
                    to: "Blood Sugar ↓",
                    strength: "Strong",
                    detail: "Days with 4000+ steps show 15% lower post-meal glucose",
                    color: SevaColors.activity
                )
                CorrelationCard(
                    from: "Water ↑",
                    to: "Energy ↑",
                    strength: "Moderate",
                    detail: "2L+ water days correlate with 20% more active minutes",
                    color: SevaColors.hydration
                )
                CorrelationCard(
                    from: "Missed Meds",
                    to: "BP Spike",
                    strength: "Strong",
                    detail: "BP readings rise 8-12 mmHg on days Amlodipine is missed",
                    color: SevaColors.missed
                )
            }
        }
    }
    
    // MARK: - Generate Report
    var generateReportCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.richtext.fill")
                .font(.system(size: 36))
                .foregroundColor(SevaColors.records)
            
            Text("Generate Health Report")
                .font(SevaTypography.caregiverHeading)
                .foregroundColor(.white)
            
            Text("Create a comprehensive PDF report to share with your doctor at your next appointment.")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
            
            Button {
                showDetailReport = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "doc.badge.plus")
                    Text("Generate \(selectedPeriod.rawValue) Report")
                }
                .font(SevaTypography.elderlyCaption.bold())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [SevaColors.records, SevaColors.coach],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(20)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Enums
enum ReportPeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case quarter = "3 Months"
    case year = "Year"
    
    var dateRange: String {
        switch self {
        case .week: return "Feb 7 – Feb 13, 2026"
        case .month: return "Jan 14 – Feb 13, 2026"
        case .quarter: return "Nov 13, 2025 – Feb 13, 2026"
        case .year: return "Feb 2025 – Feb 2026"
        }
    }
    
    var sampleScores: [Double] {
        switch self {
        case .week: return [78, 80, 84, 82, 86, 83, 84]
        case .month: return [72, 74, 76, 78, 80, 78, 82, 80, 84, 82, 86, 83, 84]
        case .quarter: return [65, 68, 72, 74, 78, 76, 80, 82, 84, 82, 86, 84]
        case .year: return [55, 60, 65, 68, 72, 74, 78, 76, 80, 82, 84, 84]
        }
    }
}

enum ReportModule: String, CaseIterable {
    case all = "All"
    case medication = "Meds"
    case nutrition = "Food"
    case activity = "Steps"
    case hydration = "Water"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .medication: return "pill.fill"
        case .nutrition: return "fork.knife"
        case .activity: return "figure.walk"
        case .hydration: return "drop.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .all: return SevaColors.records
        case .medication: return SevaColors.medication
        case .nutrition: return SevaColors.nutrition
        case .activity: return SevaColors.activity
        case .hydration: return SevaColors.hydration
        }
    }
}

// MARK: - Trend Line Chart
struct TrendLineChart: View {
    let data: [Double]
    let color: Color
    var height: CGFloat = 100
    
    var body: some View {
        GeometryReader { geo in
            let maxVal = data.max() ?? 1
            let minVal = data.min() ?? 0
            let range = max(maxVal - minVal, 1)
            let stepX = geo.size.width / CGFloat(data.count - 1)
            
            ZStack {
                // Grid lines
                ForEach(0..<4) { i in
                    Path { path in
                        let y = geo.size.height * CGFloat(i) / 3
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
                }
                
                // Gradient fill
                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height))
                    for (i, val) in data.enumerated() {
                        let x = CGFloat(i) * stepX
                        let y = geo.size.height - ((val - minVal) / range) * geo.size.height
                        if i == 0 {
                            path.addLine(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                    path.addLine(to: CGPoint(x: CGFloat(data.count - 1) * stepX, y: geo.size.height))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.3), color.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                // Line
                Path { path in
                    for (i, val) in data.enumerated() {
                        let x = CGFloat(i) * stepX
                        let y = geo.size.height - ((val - minVal) / range) * geo.size.height
                        if i == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                
                // End dot
                if let last = data.last {
                    let x = CGFloat(data.count - 1) * stepX
                    let y = geo.size.height - ((last - minVal) / range) * geo.size.height
                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)
                        .position(x: x, y: y)
                }
            }
        }
        .frame(height: height)
    }
}

// MARK: - Score Breakdown Pill
struct ScoreBreakdownPill: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Module Report Card
struct ModuleReportCard: View {
    let module: String
    let icon: String
    let score: Int
    let trend: String
    let positive: Bool
    let color: Color
    let metrics: [(String, String)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(module)
                    .font(SevaTypography.caregiverHeading)
                    .foregroundColor(.white)
                Spacer()
                
                HStack(spacing: 4) {
                    Text("\(score)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(trend)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(positive ? SevaColors.taken : SevaColors.missed)
                        Text("/100")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * Double(score) / 100)
                }
            }
            .frame(height: 6)
            
            // Metrics
            HStack(spacing: 0) {
                ForEach(metrics, id: \.0) { label, value in
                    VStack(spacing: 2) {
                        Text(value)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        Text(label)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Analytics Chart Card
struct AnalyticsChartCard: View {
    let title: String
    let data: [Double]
    let labels: [String]
    let color: Color
    let unit: String
    var targetLine: Double? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(SevaTypography.caregiverHeading)
                .foregroundColor(.white)
            
            // Bar chart
            GeometryReader { geo in
                let maxVal = max(data.max() ?? 1, targetLine ?? 0) * 1.1
                
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Array(data.enumerated()), id: \.offset) { i, val in
                        VStack(spacing: 4) {
                            Text(unit == "%" ? "\(Int(val))" : (val >= 1000 ? String(format: "%.1fk", val / 1000) : "\(Int(val))"))
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.4))
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    targetLine != nil && val >= targetLine! ?
                                    color : color.opacity(0.6)
                                )
                                .frame(height: max(4, geo.size.height * 0.7 * val / maxVal))
                            
                            Text(labels[i])
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                
                // Target line
                if let target = targetLine {
                    let y = geo.size.height - geo.size.height * 0.7 * target / maxVal - 16
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
                    .foregroundColor(SevaColors.pending)
                }
            }
            .frame(height: 160)
        }
        .padding(16)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Analytics Metric Grid
struct AnalyticsMetric: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let icon: String
    let color: Color
}

struct AnalyticsMetricGrid: View {
    let metrics: [AnalyticsMetric]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(metrics) { m in
                HStack(spacing: 10) {
                    Image(systemName: m.icon)
                        .font(.system(size: 18))
                        .foregroundColor(m.color)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 1) {
                        Text(m.value)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                        Text(m.label)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    Spacer()
                }
                .padding(12)
                .background(SevaColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Insight Bubble
struct InsightBubble: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(4)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Macro Bar
struct MacroBar: View {
    let label: String
    let current: Double
    let target: Double
    let color: Color
    let unit: String
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                Text("\(Int(current))/\(Int(target))\(unit)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(current >= target ? SevaColors.taken : (current >= target * 0.8 ? .white : SevaColors.missed))
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.1))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(current >= target ? SevaColors.taken : color)
                        .frame(width: geo.size.width * min(current / target, 1.0))
                }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - Correlation Card
struct CorrelationCard: View {
    let from: String
    let to: String
    let strength: String
    let detail: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(from)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
                Image(systemName: "arrow.right")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.3))
                Text(to)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 80)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(strength)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(color.opacity(0.15))
                        .clipShape(Capsule())
                }
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(2)
            }
        }
        .padding(14)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Detailed Report View
struct DetailedReportView: View {
    let period: ReportPeriod
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Report header
                    VStack(spacing: 8) {
                        Image(systemName: "doc.richtext.fill")
                            .font(.system(size: 48))
                            .foregroundColor(SevaColors.records)
                        
                        Text("Health Report")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(period.dateRange)
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("Prepared for: Lakshmi Devi (68F)")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.top, 16)
                    
                    // Summary stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("EXECUTIVE SUMMARY")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(SevaColors.records)
                            .tracking(1)
                        
                        ReportStatRow(label: "Overall Health Score", value: "84/100", change: "+6")
                        ReportStatRow(label: "Medication Adherence", value: "89%", change: "+5%")
                        ReportStatRow(label: "Avg Daily Calories", value: "1,480 kcal", change: "-120")
                        ReportStatRow(label: "Avg Daily Steps", value: "3,200", change: "+800")
                        ReportStatRow(label: "Avg Water Intake", value: "1.7L", change: "+0.2L")
                        ReportStatRow(label: "Missed Med Doses", value: "3", change: "-2")
                    }
                    .padding(16)
                    .background(SevaColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Key findings
                    VStack(alignment: .leading, spacing: 10) {
                        Text("KEY FINDINGS")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(SevaColors.records)
                            .tracking(1)
                        
                        FindingRow(number: 1, text: "Medication adherence improved 5% with morning reminders", positive: true)
                        FindingRow(number: 2, text: "Protein intake consistently below recommendation (48g vs 60g target)", positive: false)
                        FindingRow(number: 3, text: "Step count increased 25% following gentle walking program", positive: true)
                        FindingRow(number: 4, text: "Weekend hydration drops significantly (1.5L vs 1.8L weekdays)", positive: false)
                        FindingRow(number: 5, text: "Strong correlation: higher step days → lower post-meal glucose", positive: true)
                    }
                    .padding(16)
                    .background(SevaColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Recommendations
                    VStack(alignment: .leading, spacing: 10) {
                        Text("RECOMMENDATIONS")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(SevaColors.coach)
                            .tracking(1)
                        
                        RecommendationRow(icon: "fork.knife", text: "Increase daily protein to 60g — add 1 cup dal or 100g paneer")
                        RecommendationRow(icon: "drop.fill", text: "Set weekend water reminders — intake drops 17% on weekends")
                        RecommendationRow(icon: "pill.fill", text: "Move evening Metformin reminder to dinner time for better compliance")
                        RecommendationRow(icon: "figure.walk", text: "Continue walking program — strong positive impact on glucose control")
                    }
                    .padding(16)
                    .background(SevaColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Share buttons
                    VStack(spacing: 12) {
                        Button {} label: {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share with Doctor")
                            }
                            .font(SevaTypography.elderlyCaption.bold())
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(SevaColors.records)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        
                        Button {} label: {
                            HStack {
                                Image(systemName: "printer")
                                Text("Print Report")
                            }
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(SevaColors.records)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("Report")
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

struct ReportStatRow: View {
    let label: String
    let value: String
    let change: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            Text(change)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(change.hasPrefix("-") && !label.contains("Missed") ? SevaColors.missed : SevaColors.taken)
                .frame(width: 50, alignment: .trailing)
        }
    }
}

struct FindingRow: View {
    let number: Int
    let text: String
    let positive: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Circle().fill(positive ? SevaColors.taken.opacity(0.2) : SevaColors.pending.opacity(0.2)))
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

struct RecommendationRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(SevaColors.coach)
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(10)
        .background(SevaColors.coach.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
