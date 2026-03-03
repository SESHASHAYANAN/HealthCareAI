import SwiftUI

struct AppointmentsView: View {
    @State private var selectedTab: AppointmentTab = .upcoming
    @State private var showNewAppointment = false
    @State private var showRefillTracker = false
    @State private var appointments = DoctorAppointment.sampleAppointments
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Next appointment hero
                if let next = appointments.first(where: { !$0.isPast }) {
                    nextAppointmentHero(next)
                }
                
                // Tab selector
                appointmentTabSelector
                
                // Content
                ScrollView {
                    VStack(spacing: 14) {
                        switch selectedTab {
                        case .upcoming:
                            upcomingSection
                        case .past:
                            pastSection
                        case .refills:
                            refillsSection
                        case .reminders:
                            remindersSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 80)
                }
            }
            .background(SevaColors.background)
            .navigationTitle("Appointments")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showNewAppointment = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(SevaColors.records)
                    }
                }
            }
            .sheet(isPresented: $showNewAppointment) {
                NewAppointmentSheet()
            }
        }
    }
    
    // MARK: - Next Appointment Hero
    func nextAppointmentHero(_ appointment: DoctorAppointment) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(appointment.specialtyColor.opacity(0.2))
                        .frame(width: 56, height: 56)
                    Text(appointment.doctorEmoji)
                        .font(.system(size: 28))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Next Appointment")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(SevaColors.records)
                    Text(appointment.doctorName)
                        .font(SevaTypography.elderlyHeading)
                        .foregroundColor(.white)
                    Text(appointment.specialty)
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(appointment.daysUntil)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(SevaColors.records)
                    Text("days left")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            
            // Date & time bar
            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.system(size: 14))
                    Text(appointment.dateString)
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.7))
                
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 14))
                    Text(appointment.timeString)
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                HStack(spacing: 6) {
                    Image(systemName: "mappin")
                        .font(.system(size: 14))
                    Text(appointment.location)
                        .font(.system(size: 13))
                }
                .foregroundColor(.white.opacity(0.5))
            }
            
            // Prep checklist
            if !appointment.prepItems.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("PREPARATION")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(SevaColors.records)
                        .tracking(1)
                    
                    ForEach(appointment.prepItems, id: \.self) { item in
                        HStack(spacing: 8) {
                            Image(systemName: "circle")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.3))
                            Text(item)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }
                .padding(12)
                .background(SevaColors.records.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(SevaColors.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(SevaColors.records.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    // MARK: - Tab Selector
    var appointmentTabSelector: some View {
        HStack(spacing: 0) {
            ForEach(AppointmentTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedTab = tab }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 15))
                        Text(tab.rawValue)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(selectedTab == tab ? SevaColors.records : .white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .overlay(alignment: .bottom) {
                        if selectedTab == tab {
                            Rectangle()
                                .fill(SevaColors.records)
                                .frame(height: 2)
                        }
                    }
                }
            }
        }
        .background(Color.white.opacity(0.04))
    }
    
    // MARK: - Upcoming
    var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(appointments.filter { !$0.isPast }) { appt in
                AppointmentCard(appointment: appt, isPast: false)
            }
        }
    }
    
    // MARK: - Past
    var pastSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(appointments.filter { $0.isPast }) { appt in
                AppointmentCard(appointment: appt, isPast: true)
            }
        }
    }
    
    // MARK: - Refills
    var refillsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Medication Refills", icon: "pills.fill")
            
            ForEach(MedicationRefill.sampleRefills) { refill in
                RefillCard(refill: refill)
            }
            
            // Nearby pharmacies
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Nearby Pharmacies", icon: "cross.case.fill")
                
                PharmacyCard(name: "Apollo Pharmacy", distance: "0.8 km", phone: "+91 44 2345 6789", isOpen: true)
                PharmacyCard(name: "MedPlus", distance: "1.2 km", phone: "+91 44 2345 6790", isOpen: true)
                PharmacyCard(name: "Wellness Forever", distance: "2.1 km", phone: "+91 44 2345 6791", isOpen: false)
            }
        }
    }
    
    // MARK: - Reminders
    var remindersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Active Reminders", icon: "bell.fill")
            
            ForEach(HealthReminder.sampleReminders) { reminder in
                ReminderCard(reminder: reminder)
            }
            
            // Add reminder
            Button { } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Custom Reminder")
                }
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(SevaColors.records)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(SevaColors.records.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}

// MARK: - Enums & Models
enum AppointmentTab: String, CaseIterable {
    case upcoming = "Upcoming"
    case past = "Past"
    case refills = "Refills"
    case reminders = "Reminders"
    
    var icon: String {
        switch self {
        case .upcoming: return "calendar"
        case .past: return "clock.arrow.counterclockwise"
        case .refills: return "pills.fill"
        case .reminders: return "bell.fill"
        }
    }
}

struct DoctorAppointment: Identifiable {
    let id = UUID()
    let doctorName: String
    let specialty: String
    let doctorEmoji: String
    let dateString: String
    let timeString: String
    let location: String
    let isPast: Bool
    let daysUntil: String
    let prepItems: [String]
    let notes: String
    
    var specialtyColor: Color {
        switch specialty {
        case "Endocrinologist": return SevaColors.medication
        case "Cardiologist": return SevaColors.missed
        case "General Physician": return SevaColors.records
        case "Ophthalmologist": return SevaColors.hydration
        case "Orthopedic": return SevaColors.activity
        default: return SevaColors.coach
        }
    }
    
    static var sampleAppointments: [DoctorAppointment] {
        [
            DoctorAppointment(
                doctorName: "Dr. Suresh Patel", specialty: "Endocrinologist", doctorEmoji: "👨‍⚕️",
                dateString: "Feb 20, 2026", timeString: "10:30 AM", location: "Apollo Hospital",
                isPast: false, daysUntil: "7",
                prepItems: ["Fasting blood sugar (8hr fast)", "Bring HbA1c report", "List of current medications", "Blood pressure log"],
                notes: ""
            ),
            DoctorAppointment(
                doctorName: "Dr. Kavitha Nair", specialty: "Cardiologist", doctorEmoji: "👩‍⚕️",
                dateString: "Mar 5, 2026", timeString: "2:00 PM", location: "Heart Care Clinic",
                isPast: false, daysUntil: "20",
                prepItems: ["ECG from last visit", "BP readings for 2 weeks"],
                notes: ""
            ),
            DoctorAppointment(
                doctorName: "Dr. Anand Kumar", specialty: "Ophthalmologist", doctorEmoji: "👨‍⚕️",
                dateString: "Mar 20, 2026", timeString: "11:00 AM", location: "Sankara Nethralaya",
                isPast: false, daysUntil: "35",
                prepItems: ["Dilating drops needed — arrange pickup"],
                notes: ""
            ),
            DoctorAppointment(
                doctorName: "Dr. Ramesh", specialty: "General Physician", doctorEmoji: "👨‍⚕️",
                dateString: "Jan 15, 2026", timeString: "10:00 AM", location: "Family Clinic",
                isPast: true, daysUntil: "0",
                prepItems: [],
                notes: "Reviewed HbA1c: 7.5%. Continued Metformin. Added B12 supplement."
            ),
            DoctorAppointment(
                doctorName: "Dr. Meera Sharma", specialty: "Orthopedic", doctorEmoji: "👩‍⚕️",
                dateString: "Dec 22, 2025", timeString: "3:00 PM", location: "Bone & Joint Centre",
                isPast: true, daysUntil: "0",
                prepItems: [],
                notes: "Knee X-ray normal. Continue Calcium + D3. Walking exercises recommended."
            ),
        ]
    }
}

struct MedicationRefill: Identifiable {
    let id = UUID()
    let medication: String
    let dosage: String
    let daysLeft: Int
    let lastRefillDate: String
    let icon: String
    
    var urgency: Color {
        if daysLeft <= 3 { return SevaColors.missed }
        if daysLeft <= 7 { return SevaColors.pending }
        return SevaColors.taken
    }
    
    var urgencyLabel: String {
        if daysLeft <= 3 { return "Urgent" }
        if daysLeft <= 7 { return "Soon" }
        return "OK"
    }
    
    static var sampleRefills: [MedicationRefill] {
        [
            MedicationRefill(medication: "Metformin", dosage: "500mg BD", daysLeft: 3, lastRefillDate: "Jan 15", icon: "pill.fill"),
            MedicationRefill(medication: "Amlodipine", dosage: "5mg OD", daysLeft: 8, lastRefillDate: "Jan 20", icon: "pill.fill"),
            MedicationRefill(medication: "Atorvastatin", dosage: "10mg OD", daysLeft: 15, lastRefillDate: "Jan 28", icon: "pill.fill"),
            MedicationRefill(medication: "Calcium + D3", dosage: "OD", daysLeft: 5, lastRefillDate: "Jan 18", icon: "capsule.fill"),
            MedicationRefill(medication: "Aspirin", dosage: "75mg OD", daysLeft: 22, lastRefillDate: "Feb 1", icon: "pill.fill"),
        ]
    }
}

struct HealthReminder: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let time: String
    let frequency: String
    let icon: String
    let color: Color
    let isEnabled: Bool
    
    static var sampleReminders: [HealthReminder] {
        [
            HealthReminder(title: "Morning Medicines", detail: "Metformin, Amlodipine, Aspirin",
                          time: "8:00 AM", frequency: "Daily", icon: "pill.fill",
                          color: SevaColors.medication, isEnabled: true),
            HealthReminder(title: "Evening Medicines", detail: "Atorvastatin, Calcium + D3",
                          time: "8:00 PM", frequency: "Daily", icon: "pill.fill",
                          color: SevaColors.medication, isEnabled: true),
            HealthReminder(title: "Check Blood Sugar", detail: "Fasting + post-meal",
                          time: "7:00 AM", frequency: "Tue, Fri", icon: "drop.fill",
                          color: SevaColors.missed, isEnabled: true),
            HealthReminder(title: "Walking Time", detail: "Temple walk — at least 20 min",
                          time: "10:00 AM", frequency: "Daily", icon: "figure.walk",
                          color: SevaColors.activity, isEnabled: true),
            HealthReminder(title: "Water Reminder", detail: "Drink 1 glass of water",
                          time: "Every 2 hrs", frequency: "Daily", icon: "drop.fill",
                          color: SevaColors.hydration, isEnabled: false),
            HealthReminder(title: "Dr. Suresh Appointment", detail: "Fasting required — no food after 10 PM",
                          time: "Feb 20", frequency: "One-time", icon: "calendar",
                          color: SevaColors.records, isEnabled: true),
        ]
    }
}

// MARK: - Supporting Views
struct AppointmentCard: View {
    let appointment: DoctorAppointment
    let isPast: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(appointment.specialtyColor.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Text(appointment.doctorEmoji)
                        .font(.system(size: 22))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(appointment.doctorName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text(appointment.specialty)
                        .font(.system(size: 14))
                        .foregroundColor(appointment.specialtyColor)
                }
                
                Spacer()
                
                if !isPast {
                    Text("\(appointment.daysUntil)d")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(SevaColors.records)
                }
            }
            
            HStack(spacing: 16) {
                Label(appointment.dateString, systemImage: "calendar")
                Label(appointment.timeString, systemImage: "clock")
            }
            .font(.system(size: 13))
            .foregroundColor(.white.opacity(0.5))
            
            if isPast && !appointment.notes.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "note.text")
                        .foregroundColor(SevaColors.coach)
                    Text(appointment.notes)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(2)
                }
                .padding(10)
                .background(SevaColors.coach.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(14)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .opacity(isPast ? 0.7 : 1.0)
    }
}

struct RefillCard: View {
    let refill: MedicationRefill
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(refill.urgency.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: refill.icon)
                    .font(.system(size: 18))
                    .foregroundColor(refill.urgency)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                Text(refill.medication)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(refill.dosage) • Last refill: \(refill.lastRefillDate)")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(refill.daysLeft) days")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(refill.urgency)
                
                Text(refill.urgencyLabel)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(refill.urgency)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(refill.urgency.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
        .padding(14)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct PharmacyCard: View {
    let name: String
    let distance: String
    let phone: String
    let isOpen: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "cross.case.fill")
                .font(.system(size: 20))
                .foregroundColor(SevaColors.taken)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    Text(isOpen ? "Open" : "Closed")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isOpen ? SevaColors.taken : SevaColors.missed)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background((isOpen ? SevaColors.taken : SevaColors.missed).opacity(0.15))
                        .clipShape(Capsule())
                }
                Text("\(distance) away • \(phone)")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
            
            Button { } label: {
                Image(systemName: "phone.fill")
                    .font(.system(size: 16))
                    .foregroundColor(SevaColors.taken)
                    .frame(width: 36, height: 36)
                    .background(SevaColors.taken.opacity(0.15))
                    .clipShape(Circle())
            }
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ReminderCard: View {
    let reminder: HealthReminder
    @State private var enabled: Bool
    
    init(reminder: HealthReminder) {
        self.reminder = reminder
        _enabled = State(initialValue: reminder.isEnabled)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: reminder.icon)
                .font(.system(size: 18))
                .foregroundColor(reminder.color)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(reminder.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                
                HStack(spacing: 8) {
                    Text(reminder.time)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(reminder.color)
                    Text("•")
                        .foregroundColor(.white.opacity(0.2))
                    Text(reminder.frequency)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                }
                
                if !reminder.detail.isEmpty {
                    Text(reminder.detail)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            Toggle("", isOn: $enabled)
                .tint(reminder.color)
                .labelsHidden()
        }
        .padding(14)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - New Appointment Sheet
struct NewAppointmentSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var doctorName = ""
    @State private var specialty = "General Physician"
    @State private var date = Date()
    @State private var location = ""
    @State private var notes = ""
    @State private var remindBefore = "1 day"
    
    let specialties = ["General Physician", "Endocrinologist", "Cardiologist", "Ophthalmologist", "Orthopedic", "Nephrologist", "Dermatologist"]
    let remindOptions = ["1 hour", "3 hours", "1 day", "2 days", "1 week"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Doctor") {
                    TextField("Doctor name", text: $doctorName)
                    Picker("Specialty", selection: $specialty) {
                        ForEach(specialties, id: \.self) { Text($0) }
                    }
                }
                
                Section("Schedule") {
                    DatePicker("Date & Time", selection: $date, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    TextField("Location / Hospital", text: $location)
                }
                
                Section("Reminder") {
                    Picker("Remind me before", selection: $remindBefore) {
                        ForEach(remindOptions, id: \.self) { Text($0) }
                    }
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
                
                Section("Preparation Checklist") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Common prep items will be suggested based on specialty")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        if specialty == "Endocrinologist" {
                            PrepSuggestion(text: "8-hour fasting required")
                            PrepSuggestion(text: "Bring HbA1c report")
                            PrepSuggestion(text: "Blood pressure log for 2 weeks")
                        } else if specialty == "Cardiologist" {
                            PrepSuggestion(text: "Bring previous ECG")
                            PrepSuggestion(text: "BP readings for 2 weeks")
                            PrepSuggestion(text: "Lipid panel results")
                        } else if specialty == "Ophthalmologist" {
                            PrepSuggestion(text: "Arrange pickup (dilating drops)")
                            PrepSuggestion(text: "Current glasses prescription")
                        }
                    }
                }
                
                Section {
                    Button("Book Appointment") {
                        dismiss()
                    }
                    .disabled(doctorName.isEmpty)
                }
            }
            .navigationTitle("New Appointment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct PrepSuggestion: View {
    let text: String
    @State private var checked = false
    
    var body: some View {
        Button {
            checked.toggle()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(checked ? SevaColors.taken : .secondary)
                Text(text)
                    .font(.system(size: 14))
                    .foregroundColor(checked ? .secondary : .primary)
            }
        }
    }
}
