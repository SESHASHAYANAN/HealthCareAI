import SwiftUI
import SwiftData

struct EmergencySOSView: View {
    @State private var service = FallDetectionService.shared
    @State private var showMedicalID = false
    @State private var showEditContacts = false
    @State private var showFallSettings = false
    @State private var sosPressed = false
    @State private var pulseAnimation = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // SOS Button
                    sosButton
                    
                    // Medical ID preview
                    medicalIDCard
                    
                    // Emergency contacts
                    emergencyContacts
                    
                    // Fall detection
                    fallDetection
                    
                    // Recent events
                    recentEvents
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("Emergency")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showMedicalID = true
                    } label: {
                        Image(systemName: "staroflife.fill")
                            .foregroundColor(SevaColors.missed)
                    }
                }
            }
            .sheet(isPresented: $showMedicalID) {
                MedicalIDView()
            }
            .sheet(isPresented: $showEditContacts) {
                EditContactsSheet(contacts: $service.emergencyContacts)
            }
            .sheet(isPresented: $showFallSettings) {
                FallSettingsSheet(service: service)
            }
            #if os(iOS)
            .fullScreenCover(isPresented: $service.showFallAlert) {
                FallAlertView(service: service)
            }
            #else
            .sheet(isPresented: $service.showFallAlert) {
                FallAlertView(service: service)
            }
            #endif
        }
    }
    
    // MARK: - SOS Button
    var sosButton: some View {
        VStack(spacing: 16) {
            Text("Press & Hold for Emergency")
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.5))
            
            ZStack {
                // Outer pulse rings
                ForEach(0..<3, id: \.self) { ring in
                    Circle()
                        .stroke(SevaColors.missed.opacity(0.15 - Double(ring) * 0.05), lineWidth: 2)
                        .frame(width: CGFloat(180 + ring * 40), height: CGFloat(180 + ring * 40))
                        .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(ring) * 0.3),
                            value: pulseAnimation
                        )
                }
                
                // Main SOS button
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "#FF4444"), Color(hex: "#CC0000")],
                            center: .center,
                            startRadius: 10,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .overlay {
                        VStack(spacing: 6) {
                            Image(systemName: "sos")
                                .font(.system(size: 44, weight: .bold))
                                .foregroundColor(.white)
                            Text("HOLD 3s")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .shadow(color: SevaColors.missed.opacity(0.5), radius: 20)
                    .scaleEffect(sosPressed ? 0.92 : 1.0)
                    .onLongPressGesture(minimumDuration: 3.0) {
                        service.triggerEmergencyCall()
                    } onPressingChanged: { pressing in
                        withAnimation(.spring(response: 0.2)) {
                            sosPressed = pressing
                        }
                    }
            }
            
            Text("Calls emergency contacts & shares location")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
        .onAppear { pulseAnimation = true }
    }
    
    // MARK: - Medical ID Card
    var medicalIDCard: some View {
        Button {
            showMedicalID = true
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "staroflife.fill")
                        .font(.system(size: 20))
                        .foregroundColor(SevaColors.missed)
                    Text("Medical ID")
                        .font(SevaTypography.caregiverHeading)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.3))
                }
                
                HStack(spacing: 20) {
                    MiniIDField(label: "Blood", value: service.bloodType)
                    MiniIDField(label: "Age", value: "68")
                    MiniIDField(label: "Allergies", value: "None")
                    MiniIDField(label: "Donor", value: service.organDonor ? "Yes" : "No")
                }
                
                if !service.emergencyNotes.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(SevaColors.pending)
                        Text(service.emergencyNotes)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(2)
                    }
                    .padding(10)
                    .background(SevaColors.pending.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(SevaColors.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(SevaColors.missed.opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Emergency Contacts
    var emergencyContacts: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Emergency Contacts", icon: "phone.fill")
                Spacer()
                Button {
                    showEditContacts = true
                } label: {
                    Text("Edit")
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(SevaColors.hydration)
                }
            }
            
            ForEach(service.emergencyContacts) { contact in
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(contact.isPrimary ? SevaColors.missed.opacity(0.15) : Color.white.opacity(0.08))
                            .frame(width: 48, height: 48)
                        Text(String(contact.name.prefix(1)))
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(contact.isPrimary ? SevaColors.missed : .white)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(contact.name)
                                .font(SevaTypography.elderlyBody)
                                .foregroundColor(.white)
                            if contact.isPrimary {
                                Text("PRIMARY")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(SevaColors.missed)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(SevaColors.missed.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                        }
                        Text("\(contact.relationship) • \(contact.phone)")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    Spacer()
                    
                    Button { } label: {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 18))
                            .foregroundColor(SevaColors.taken)
                            .frame(width: 40, height: 40)
                            .background(SevaColors.taken.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
                .padding(12)
                .background(SevaColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
    
    // MARK: - Fall Detection
    var fallDetection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Fall Detection", icon: "figure.fall")
            
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Auto Fall Detection")
                            .font(SevaTypography.elderlyBody)
                            .foregroundColor(.white)
                        Text(service.isEnabled ? "Active — monitoring motion" : "Disabled")
                            .font(.system(size: 14))
                            .foregroundColor(service.isEnabled ? SevaColors.taken : .white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $service.isEnabled)
                        .tint(SevaColors.taken)
                        .labelsHidden()
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Sensitivity")
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                        Text(service.sensitivity.description)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Picker("", selection: $service.sensitivity) {
                        ForEach(FallDetectionService.FallSensitivity.allCases, id: \.self) {
                            Text($0.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 180)
                }
                
                Divider().background(Color.white.opacity(0.1))
                
                // Test fall detection
                Button {
                    service.simulateFall()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "figure.fall")
                        Text("Test Fall Detection")
                    }
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(SevaColors.pending)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(SevaColors.pending.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    // MARK: - Recent Events
    var recentEvents: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Recent Events", icon: "clock.arrow.circlepath")
            
            if service.fallCount == 0 {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 24))
                        .foregroundColor(SevaColors.taken)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("No falls detected")
                            .font(SevaTypography.elderlyBody)
                            .foregroundColor(.white)
                        Text("Fall detection has been active for 14 days")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SevaColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                ForEach(0..<min(service.fallCount, 3), id: \.self) { i in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(i == 0 ? SevaColors.pending : SevaColors.taken)
                            .frame(width: 10, height: 10)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(i == 0 ? "Fall detected — Alert cancelled by user" : "Test fall — System working normally")
                                .font(SevaTypography.elderlyCaption)
                                .foregroundColor(.white)
                            Text(i == 0 ? "Today" : "\(i + 1) days ago")
                                .font(.system(size: 13))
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
}

struct MiniIDField: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Fall Alert View (Full Screen)
struct FallAlertView: View {
    @Bindable var service: FallDetectionService
    @State private var timer: Timer?
    @State private var flash = false
    
    var body: some View {
        ZStack {
            // Flashing red background
            Color(hex: flash ? "#330000" : "#1A0000")
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5).repeatForever(), value: flash)
            
            VStack(spacing: 32) {
                Spacer()
                
                // Alert icon
                Image(systemName: "figure.fall")
                    .font(.system(size: 80))
                    .foregroundColor(SevaColors.missed)
                    .symbolEffect(.pulse, isActive: true)
                
                Text("Fall Detected")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Calling emergency contacts in")
                    .font(SevaTypography.elderlyBody)
                    .foregroundColor(.white.opacity(0.7))
                
                // Countdown
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 8)
                        .frame(width: 140, height: 140)
                    
                    Circle()
                        .trim(from: 0, to: Double(service.countdownSeconds) / 30.0)
                        .stroke(SevaColors.missed, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(service.countdownSeconds)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                
                Text("seconds")
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                // Cancel button
                Button {
                    timer?.invalidate()
                    service.cancelAlert()
                } label: {
                    Text("I'm OK — Cancel Alert")
                        .font(SevaTypography.elderlyBody.bold())
                        .foregroundColor(.white)
                        .frame(height: 60)
                        .frame(maxWidth: .infinity)
                        .background(SevaColors.taken)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal, 32)
                }
                
                // Call now button
                Button {
                    timer?.invalidate()
                    service.triggerEmergencyCall()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "phone.fill")
                        Text("Call Now")
                    }
                    .font(SevaTypography.elderlyBody)
                    .foregroundColor(SevaColors.missed)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            flash = true
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [service] _ in
                Task { @MainActor in
                    service.decrementCountdown()
                }
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
}

// MARK: - Medical ID View
struct MedicalIDView: View {
    @Environment(\.dismiss) var dismiss
    @Query private var users: [User]
    @State private var service = FallDetectionService.shared
    
    private var user: User? { users.first }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "staroflife.fill")
                            .font(.system(size: 40))
                            .foregroundColor(SevaColors.missed)
                        
                        Text("Medical ID")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Show to first responders in an emergency")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.vertical, 24)
                    
                    // Patient Info
                    VStack(spacing: 0) {
                        IDRow(label: "Name", value: user?.name ?? "Lakshmi Devi")
                        IDRow(label: "Age", value: "\(user?.age ?? 68) years")
                        IDRow(label: "Gender", value: user?.gender ?? "Female")
                        IDRow(label: "Blood Type", value: service.bloodType)
                        IDRow(label: "Weight", value: String(format: "%.0f kg", user?.weight ?? 55))
                        IDRow(label: "Height", value: String(format: "%.0f cm", user?.height ?? 155))
                        IDRow(label: "Organ Donor", value: service.organDonor ? "Yes" : "No")
                    }
                    .background(SevaColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 16)
                    
                    // Conditions
                    VStack(alignment: .leading, spacing: 10) {
                        IDSectionTitle(title: "Medical Conditions")
                        
                        let conditions = user?.conditions ?? [.diabetes, .hypertension, .arthritis, .vitaminDDeficiency]
                        FlowLayout(spacing: 8) {
                            ForEach(conditions, id: \.self) { condition in
                                Text(condition.rawValue)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(SevaColors.missed.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(16)
                    
                    // Allergies
                    VStack(alignment: .leading, spacing: 10) {
                        IDSectionTitle(title: "Allergies")
                        
                        let allergies = user?.allergies ?? []
                        if allergies.isEmpty {
                            Text("No known allergies")
                                .font(.system(size: 16))
                                .foregroundColor(SevaColors.taken)
                        } else {
                            FlowLayout(spacing: 8) {
                                ForEach(allergies, id: \.self) { allergy in
                                    Text("⚠️ \(allergy)")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(SevaColors.pending.opacity(0.15))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                    .padding(16)
                    
                    // Current Medications
                    VStack(alignment: .leading, spacing: 10) {
                        IDSectionTitle(title: "Current Medications")
                        
                        VStack(spacing: 6) {
                            MedIDRow(name: "Metformin 500mg", schedule: "Twice daily", purpose: "Diabetes")
                            MedIDRow(name: "Amlodipine 5mg", schedule: "Once daily", purpose: "Blood Pressure")
                            MedIDRow(name: "Atorvastatin 10mg", schedule: "Once daily (night)", purpose: "Cholesterol")
                            MedIDRow(name: "Calcium + D3", schedule: "Once daily", purpose: "Bone Health")
                            MedIDRow(name: "Aspirin 75mg", schedule: "Once daily", purpose: "Heart")
                        }
                    }
                    .padding(16)
                    
                    // Emergency Notes
                    if !service.emergencyNotes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            IDSectionTitle(title: "Emergency Notes")
                            
                            Text(service.emergencyNotes)
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(SevaColors.pending.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(16)
                    }
                    
                    // Emergency Contacts
                    VStack(alignment: .leading, spacing: 10) {
                        IDSectionTitle(title: "Emergency Contacts")
                        
                        ForEach(service.emergencyContacts) { contact in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(contact.name)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text(contact.relationship)
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                Spacer()
                                Text(contact.phone)
                                    .font(.system(size: 15))
                                    .foregroundColor(SevaColors.hydration)
                            }
                            .padding(12)
                            .background(Color.white.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding(16)
                }
            }
            .background(
                LinearGradient(
                    colors: [Color(hex: "#1A0000"), Color(hex: "#0A0E21")],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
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

struct IDRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        
        Divider().background(Color.white.opacity(0.1))
    }
}

struct IDSectionTitle: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(SevaColors.missed)
            .textCase(.uppercase)
            .tracking(1)
    }
}

struct MedIDRow: View {
    let name: String
    let schedule: String
    let purpose: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                Text(schedule)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.5))
            }
            Spacer()
            Text(purpose)
                .font(.system(size: 13))
                .foregroundColor(SevaColors.medication)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(SevaColors.medication.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(10)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Edit Contacts Sheet
struct EditContactsSheet: View {
    @Binding var contacts: [EmergencyContact]
    @Environment(\.dismiss) var dismiss
    @State private var newName = ""
    @State private var newRelationship = ""
    @State private var newPhone = ""
    
    var body: some View {
        NavigationStack {
            List {
                Section("Current Contacts") {
                    ForEach($contacts) { $contact in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                TextField("Name", text: $contact.name)
                                    .font(.system(size: 16, weight: .medium))
                                if contact.isPrimary {
                                    Text("PRIMARY")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(SevaColors.missed)
                                }
                            }
                            TextField("Phone", text: $contact.phone)
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            
                            Toggle("Auto-notify on fall", isOn: $contact.notify)
                                .font(.system(size: 14))
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        contacts.remove(atOffsets: indexSet)
                    }
                }
                
                Section("Add Contact") {
                    TextField("Name", text: $newName)
                    TextField("Relationship", text: $newRelationship)
                    TextField("Phone", text: $newPhone)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                    
                    Button("Add Contact") {
                        guard !newName.isEmpty && !newPhone.isEmpty else { return }
                        let contact = EmergencyContact(
                            name: newName,
                            relationship: newRelationship,
                            phone: newPhone,
                            isPrimary: false,
                            notify: true
                        )
                        contacts.append(contact)
                        newName = ""
                        newRelationship = ""
                        newPhone = ""
                    }
                    .disabled(newName.isEmpty || newPhone.isEmpty)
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

// MARK: - Fall Settings Sheet
struct FallSettingsSheet: View {
    @Bindable var service: FallDetectionService
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Detection") {
                    Toggle("Fall Detection Enabled", isOn: $service.isEnabled)
                    
                    Picker("Sensitivity", selection: $service.sensitivity) {
                        ForEach(FallDetectionService.FallSensitivity.allCases, id: \.self) {
                            Text($0.rawValue)
                        }
                    }
                }
                
                Section("Countdown Timer") {
                    HStack {
                        Text("Wait before calling")
                        Spacer()
                        Text("30 seconds")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Medical ID") {
                    Picker("Blood Type", selection: $service.bloodType) {
                        ForEach(["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"], id: \.self) {
                            Text($0)
                        }
                    }
                    Toggle("Organ Donor", isOn: $service.organDonor)
                    
                    VStack(alignment: .leading) {
                        Text("Emergency Notes")
                        TextEditor(text: $service.emergencyNotes)
                            .frame(height: 80)
                    }
                }
                
                Section("Test") {
                    Button("Simulate Fall Detection") {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            service.simulateFall()
                        }
                    }
                    .foregroundColor(SevaColors.pending)
                }
            }
            .navigationTitle("Fall Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
