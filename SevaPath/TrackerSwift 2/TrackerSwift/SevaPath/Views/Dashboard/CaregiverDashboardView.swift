import SwiftUI

struct CaregiverDashboardView: View {
    @State private var selectedPatient = 0
    @State private var showAlertDetail = false
    @State private var showCallSheet = false
    @State private var refreshing = false
    
    // Mock patient data
    let patients = CaregiverPatient.samplePatients
    
    var currentPatient: CaregiverPatient { patients[selectedPatient] }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Patient selector
                    patientSelector
                    
                    // Quick status grid
                    quickStatusGrid
                    
                    // Priority alerts
                    priorityAlerts
                    
                    // Module scores
                    moduleScores
                    
                    // Today's schedule
                    todaySchedule
                    
                    // Weekly trends
                    weeklyTrends
                    
                    // Quick actions
                    caregiverActions
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("Caregiver Dashboard")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showCallSheet = true
                    } label: {
                        Image(systemName: "phone.fill")
                            .foregroundColor(SevaColors.taken)
                    }
                }
            }
            .sheet(isPresented: $showCallSheet) {
                EmergencyContactSheet()
            }
        }
    }
    
    // MARK: - Patient Selector
    var patientSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(patients.enumerated()), id: \.offset) { index, patient in
                    Button {
                        withAnimation(.spring(response: 0.3)) { selectedPatient = index }
                    } label: {
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(selectedPatient == index ?
                                          LinearGradient(colors: [SevaColors.medication, SevaColors.activity], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                            LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 60, height: 60)
                                
                                Text(patient.emoji)
                                    .font(.system(size: 30))
                                
                                // Alert badge
                                if patient.urgentAlerts > 0 {
                                    Circle()
                                        .fill(SevaColors.missed)
                                        .frame(width: 20, height: 20)
                                        .overlay {
                                            Text("\(patient.urgentAlerts)")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        .offset(x: 22, y: -22)
                                }
                            }
                            
                            Text(patient.name.split(separator: " ").first.map(String.init) ?? patient.name)
                                .font(SevaTypography.elderlyCaption)
                                .foregroundColor(selectedPatient == index ? .white : .white.opacity(0.5))
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Quick Status Grid
    var quickStatusGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(currentPatient.name)")
                    .font(SevaTypography.elderlyHeading)
                    .foregroundColor(.white)
                Spacer()
                HealthScoreRing(
                    score: currentPatient.healthScore,
                    color: currentPatient.healthScore > 80 ? SevaColors.taken : SevaColors.pending,
                    size: 50,
                    lineWidth: 5
                )
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatusTile(
                    icon: "pill.fill",
                    label: "Meds",
                    value: "\(currentPatient.medsTaken)/\(currentPatient.medsTotal)",
                    status: currentPatient.medsTaken == currentPatient.medsTotal ? .good : (currentPatient.missedMeds > 0 ? .alert : .warning),
                    detail: currentPatient.missedMeds > 0 ? "\(currentPatient.missedMeds) missed" : "On track"
                )
                StatusTile(
                    icon: "fork.knife",
                    label: "Nutrition",
                    value: "\(currentPatient.caloriesEaten) cal",
                    status: currentPatient.carbStatus == "High" ? .alert : .good,
                    detail: "Carbs: \(currentPatient.carbStatus)"
                )
                StatusTile(
                    icon: "figure.walk",
                    label: "Activity",
                    value: "\(currentPatient.steps) steps",
                    status: currentPatient.steps >= currentPatient.stepGoal ? .good : .warning,
                    detail: "\(currentPatient.steps >= currentPatient.stepGoal ? "Goal met" : "\(currentPatient.stepGoal - currentPatient.steps) to go")"
                )
                StatusTile(
                    icon: "drop.fill",
                    label: "Water",
                    value: String(format: "%.1fL", Double(currentPatient.waterML) / 1000),
                    status: currentPatient.waterML >= Int(currentPatient.waterGoal) ? .good : (currentPatient.waterML < Int(currentPatient.waterGoal / 2) ? .alert : .warning),
                    detail: "\(currentPatient.waterGlasses) glasses"
                )
            }
        }
        .padding(16)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - Priority Alerts
    var priorityAlerts: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Priority Alerts", icon: "exclamationmark.triangle.fill")
            
            ForEach(currentPatient.alerts) { alert in
                HStack(spacing: 12) {
                    Circle()
                        .fill(alert.color)
                        .frame(width: 10, height: 10)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(alert.title)
                            .font(SevaTypography.elderlyBody)
                            .foregroundColor(.white)
                        Text(alert.detail)
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Text(alert.time)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(alert.color.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(alert.color.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
    }
    
    // MARK: - Module Scores
    var moduleScores: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Module Scores", icon: "chart.bar.fill")
            
            VStack(spacing: 10) {
                ModuleScoreBar(module: "Medication", score: currentPatient.medAdherence, color: SevaColors.medication)
                ModuleScoreBar(module: "Nutrition", score: currentPatient.nutritionScore, color: SevaColors.nutrition)
                ModuleScoreBar(module: "Activity", score: currentPatient.activityScore, color: SevaColors.activity)
                ModuleScoreBar(module: "Hydration", score: currentPatient.hydrationScore, color: SevaColors.hydration)
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Today's Schedule
    var todaySchedule: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Today's Schedule", icon: "calendar")
            
            ForEach(currentPatient.schedule) { item in
                HStack(spacing: 14) {
                    VStack {
                        Text(item.time)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(item.completed ? .white.opacity(0.4) : .white)
                    }
                    .frame(width: 55)
                    
                    Rectangle()
                        .fill(item.completed ? SevaColors.taken : SevaColors.pending)
                        .frame(width: 3, height: 44)
                        .clipShape(Capsule())
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(item.completed ? .white.opacity(0.5) : .white)
                            .strikethrough(item.completed)
                        Text(item.category)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    if item.completed {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(SevaColors.taken)
                    }
                }
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Weekly Trends
    var weeklyTrends: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "7-Day Trends", icon: "chart.line.uptrend.xyaxis")
            
            HStack(spacing: 0) {
                ForEach(Array(currentPatient.weeklyScores.enumerated()), id: \.offset) { i, score in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                score >= 80 ? SevaColors.taken :
                                score >= 60 ? SevaColors.pending :
                                SevaColors.missed
                            )
                            .frame(width: 28, height: CGFloat(score) * 0.8)
                        
                        Text(["M","T","W","T","F","S","S"][i])
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 100)
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Caregiver Actions
    var caregiverActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick Actions", icon: "bolt.fill")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                CaregiverActionButton(icon: "pill.fill", title: "Log Medication", color: SevaColors.medication)
                CaregiverActionButton(icon: "camera.fill", title: "Snap Meal", color: SevaColors.nutrition)
                CaregiverActionButton(icon: "drop.fill", title: "Log Water", color: SevaColors.hydration)
                CaregiverActionButton(icon: "doc.text.fill", title: "View Report", color: SevaColors.records)
            }
        }
    }
}

// MARK: - Status Tile
struct StatusTile: View {
    let icon: String
    let label: String
    let value: String
    let status: TileStatus
    let detail: String
    
    enum TileStatus {
        case good, warning, alert
        var color: Color {
            switch self {
            case .good: return SevaColors.taken
            case .warning: return SevaColors.pending
            case .alert: return SevaColors.missed
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(status.color)
                Spacer()
                Circle()
                    .fill(status.color)
                    .frame(width: 8, height: 8)
            }
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text(detail)
                .font(.system(size: 13))
                .foregroundColor(status.color)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(status.color.opacity(0.08))
        )
    }
}

// MARK: - Module Score Bar
struct ModuleScoreBar: View {
    let module: String
    let score: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(module)
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text("\(Int(score * 100))%")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * score, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - Caregiver Action Button
struct CaregiverActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        Button { } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                Text(title)
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(color.opacity(0.1))
            )
        }
    }
}

// MARK: - Emergency Contact Sheet
struct EmergencyContactSheet: View {
    @Environment(\.dismiss) var dismiss
    
    let contacts = [
        ("Dr. Ramesh Kumar", "Cardiologist", "📞 +91 98765 43210"),
        ("Dr. Priya Sharma", "Endocrinologist", "📞 +91 98765 43211"),
        ("Ravi (Son)", "Primary Caregiver", "📞 +91 98765 43212"),
        ("Apollo Hospital", "Emergency", "📞 108"),
    ]
    
    var body: some View {
        NavigationStack {
            List {
                Section("Emergency") {
                    Button {
                    } label: {
                        HStack {
                            Image(systemName: "phone.arrow.up.right.fill")
                                .foregroundColor(.red)
                            Text("Call 108 (Ambulance)")
                                .font(SevaTypography.elderlyBody)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                Section("Doctors & Family") {
                    ForEach(contacts, id: \.0) { name, role, phone in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(name)
                                .font(SevaTypography.elderlyBody)
                            HStack {
                                Text(role)
                                    .font(SevaTypography.elderlyCaption)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(phone)
                                    .font(.system(size: 14))
                                    .foregroundColor(SevaColors.hydration)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Emergency Contacts")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Caregiver Data Models
struct CaregiverPatient: Identifiable {
    let id = UUID()
    let name: String
    let emoji: String
    let healthScore: Int
    let urgentAlerts: Int
    let medsTaken: Int
    let medsTotal: Int
    let missedMeds: Int
    let caloriesEaten: Int
    let carbStatus: String
    let steps: Int
    let stepGoal: Int
    let waterML: Int
    let waterGoal: Double
    let waterGlasses: Int
    let medAdherence: Double
    let nutritionScore: Double
    let activityScore: Double
    let hydrationScore: Double
    let alerts: [CaregiverAlert]
    let schedule: [ScheduleItem]
    let weeklyScores: [Int]
    
    struct CaregiverAlert: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let time: String
        let color: Color
    }
    
    struct ScheduleItem: Identifiable {
        let id = UUID()
        let time: String
        let title: String
        let category: String
        let completed: Bool
    }
    
    static var samplePatients: [CaregiverPatient] {
        [
            CaregiverPatient(
                name: "Lakshmi Devi",
                emoji: "🧓",
                healthScore: 84,
                urgentAlerts: 1,
                medsTaken: 3,
                medsTotal: 6,
                missedMeds: 1,
                caloriesEaten: 1250,
                carbStatus: "OK",
                steps: 3200,
                stepGoal: 5000,
                waterML: 1500,
                waterGoal: 2000,
                waterGlasses: 6,
                medAdherence: 0.89,
                nutritionScore: 0.82,
                activityScore: 0.64,
                hydrationScore: 0.75,
                alerts: [
                    .init(title: "Missed evening Metformin", detail: "Scheduled at 6:00 PM — 2 hours overdue", time: "8:00 PM", color: SevaColors.missed),
                    .init(title: "Low water intake today", detail: "Only 1.5L of 2L target consumed", time: "3:30 PM", color: SevaColors.pending),
                    .init(title: "Morning walk completed", detail: "2,100 steps in 15 minutes", time: "7:30 AM", color: SevaColors.taken),
                ],
                schedule: [
                    .init(time: "7:00", title: "Metformin 500mg", category: "Medication", completed: true),
                    .init(time: "7:30", title: "Morning Walk", category: "Activity", completed: true),
                    .init(time: "8:00", title: "Breakfast", category: "Nutrition", completed: true),
                    .init(time: "10:00", title: "Calcium + D3", category: "Medication", completed: true),
                    .init(time: "12:30", title: "Lunch", category: "Nutrition", completed: true),
                    .init(time: "14:00", title: "Atorvastatin", category: "Medication", completed: false),
                    .init(time: "16:00", title: "Evening Stretch", category: "Activity", completed: false),
                    .init(time: "18:00", title: "Metformin 500mg", category: "Medication", completed: false),
                    .init(time: "19:00", title: "Dinner", category: "Nutrition", completed: false),
                    .init(time: "21:00", title: "Amlodipine 5mg", category: "Medication", completed: false),
                ],
                weeklyScores: [82, 84, 88, 85, 80, 86, 84]
            ),
            CaregiverPatient(
                name: "Venkatesh Rao",
                emoji: "👴",
                healthScore: 72,
                urgentAlerts: 2,
                medsTaken: 2,
                medsTotal: 4,
                missedMeds: 2,
                caloriesEaten: 980,
                carbStatus: "High",
                steps: 1200,
                stepGoal: 3000,
                waterML: 800,
                waterGoal: 1500,
                waterGlasses: 3,
                medAdherence: 0.75,
                nutritionScore: 0.65,
                activityScore: 0.40,
                hydrationScore: 0.53,
                alerts: [
                    .init(title: "2 medications missed today", detail: "Morning insulin and BP medication", time: "10:00 AM", color: SevaColors.missed),
                    .init(title: "Very low water intake", detail: "Only 800ml — dehydration risk", time: "2:00 PM", color: SevaColors.missed),
                ],
                schedule: [
                    .init(time: "7:00", title: "Insulin 10 units", category: "Medication", completed: false),
                    .init(time: "8:00", title: "Breakfast", category: "Nutrition", completed: true),
                    .init(time: "9:00", title: "Losartan 50mg", category: "Medication", completed: false),
                    .init(time: "12:30", title: "Lunch", category: "Nutrition", completed: true),
                    .init(time: "14:00", title: "Short Walk", category: "Activity", completed: false),
                ],
                weeklyScores: [70, 72, 68, 71, 74, 69, 72]
            ),
        ]
    }
}
