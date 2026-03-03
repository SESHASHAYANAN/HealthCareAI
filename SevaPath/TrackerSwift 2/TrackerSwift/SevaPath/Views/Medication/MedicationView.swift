import SwiftUI
import SwiftData

struct MedicationView: View {
    @State private var doses: [Dose] = []
    @State private var medications: [Medication] = []
    @State private var showAddMedication = false
    @State private var selectedDose: Dose? = nil
    @State private var adherenceScore: Double = 0.89
    @State private var currentStreak: Int = 12
    
    var takenCount: Int { doses.filter { $0.status == .taken }.count }
    var totalCount: Int { doses.count }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Adherence Score Header
                    adherenceHeader
                    
                    // MARK: - Today's Schedule
                    todaySchedule
                    
                    // MARK: - Medication List
                    medicationList
                    
                    // MARK: - Drug Interaction Alerts
                    interactionAlerts
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("Medications")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showAddMedication = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(SevaColors.medication)
                    }
                }
            }
            .sheet(isPresented: $showAddMedication) {
                AddMedicationSheet()
                    .presentationDetents([.large])
            }
        }
    }
    
    // MARK: - Adherence Score Header
    private var adherenceHeader: some View {
        HStack(spacing: 24) {
            HealthScoreRing(
                score: Int(adherenceScore * 100),
                label: "Adherence",
                color: SevaColors.medication,
                size: 100
            )
            
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today: \(takenCount)/\(totalCount) doses")
                        .font(SevaTypography.caregiverHeading)
                        .foregroundColor(.white)
                    
                    Text("\(currentStreak)-day streak! 🔥")
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.gamification)
                }
                
                HStack(spacing: 16) {
                    StatBadge(value: "\(takenCount)", label: "Taken", color: SevaColors.taken)
                    StatBadge(value: "\(doses.filter { $0.status == .pending }.count)", label: "Pending", color: SevaColors.pending)
                    StatBadge(value: "\(doses.filter { $0.status == .missed }.count)", label: "Missed", color: SevaColors.missed)
                }
            }
        }
        .sevaCard()
    }
    
    // MARK: - Today's Schedule
    private var todaySchedule: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today's Schedule", icon: "calendar")
            
            ForEach(doses.sorted(by: { $0.scheduledTime < $1.scheduledTime })) { dose in
                DoseRow(dose: dose) {
                    withAnimation(SevaAnimations.bouncy) {
                        if let index = doses.firstIndex(where: { $0.id == dose.id }) {
                            doses[index].markAsTaken()
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Medication List
    private var medicationList: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "My Medications", icon: "pill.fill")
            
            ForEach(medications) { med in
                MedicationRow(medication: med)
            }
        }
    }
    
    // MARK: - Drug Interaction Alerts
    private var interactionAlerts: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "⚠️ Interaction Warnings", icon: "exclamationmark.shield.fill")
            
            AlertBanner(
                message: "Space Calcium 2 hours from Atorvastatin. Take Calcium at 10 PM, Atorvastatin at 9:30 PM.",
                priority: .medium,
                action: "Got it",
                onAction: {}
            )
            
            AlertBanner(
                message: "Avoid grapefruit with Amlodipine and Atorvastatin. Can cause dangerous side effects.",
                priority: .high,
                action: nil,
                onAction: nil
            )
        }
    }
}

// MARK: - Dose Row
struct DoseRow: View {
    let dose: Dose
    let onTake: () -> Void
    
    var timeString: String {
        dose.scheduledTime.formatted(date: .omitted, time: .shortened)
    }
    
    var statusColor: Color {
        switch dose.status {
        case .taken: return SevaColors.taken
        case .pending: return dose.isOverdue ? SevaColors.missed : SevaColors.pending
        case .missed: return SevaColors.missed
        case .skipped: return SevaColors.skipped
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Time
            VStack(spacing: 2) {
                Text(timeString)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(statusColor)
                
                if dose.isOverdue {
                    Text("OVERDUE")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(SevaColors.missed)
                }
            }
            .frame(width: 65)
            
            // Timeline dot
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.2))
                    .frame(width: 32, height: 32)
                
                Image(systemName: dose.status.icon)
                    .font(.system(size: 14))
                    .foregroundColor(statusColor)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(dose.medicationName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                if let takenTime = dose.takenTime {
                    Text("Taken at \(takenTime.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 13))
                        .foregroundColor(SevaColors.taken)
                }
            }
            
            Spacer()
            
            // Action
            if dose.status == .pending {
                Button(action: onTake) {
                    Text("Take")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(SevaColors.medication)
                        .cornerRadius(20)
                }
            } else if dose.status == .taken {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(SevaColors.taken)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(SevaColors.surfaceElevated)
        )
    }
}

// MARK: - Medication Row
struct MedicationRow: View {
    let medication: Medication
    
    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: medication.colorHex))
                .frame(width: 6)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(medication.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(medication.dosage)
                        .font(.system(size: 13))
                        .foregroundColor(SevaColors.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(6)
                }
                
                HStack {
                    Image(systemName: "clock")
                        .font(.system(size: 12))
                    Text(medication.frequency.rawValue)
                        .font(.system(size: 13))
                    
                    Text("•")
                    
                    Text(medication.purpose.prefix(40) + (medication.purpose.count > 40 ? "..." : ""))
                        .font(.system(size: 13))
                }
                .foregroundColor(SevaColors.textSecondary)
                
                if medication.stockCount <= 7 {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 11))
                        Text("Low stock: \(medication.stockCount) doses remaining")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(SevaColors.warning)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(SevaColors.textTertiary)
        }
        .padding(14)
        .frame(height: 80)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(SevaColors.cardBackground)
        )
    }
}

// MARK: - Stat Badge
struct StatBadge: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(SevaColors.textSecondary)
        }
    }
}

// MARK: - Add Medication Sheet
struct AddMedicationSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var dosage = ""
    @State private var frequency: MedicationFrequency = .twiceDaily
    @State private var purpose = ""
    @State private var instructions = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Medication Details") {
                    TextField("Medicine Name", text: $name)
                    TextField("Dosage (e.g., 500mg)", text: $dosage)
                    Picker("Frequency", selection: $frequency) {
                        ForEach(MedicationFrequency.allCases, id: \.self) { freq in
                            Text(freq.rawValue).tag(freq)
                        }
                    }
                }
                
                Section("Additional Info") {
                    TextField("Purpose", text: $purpose)
                    TextField("Special Instructions", text: $instructions)
                }
            }
            .navigationTitle("Add Medication")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                }
            }
        }
    }
}
