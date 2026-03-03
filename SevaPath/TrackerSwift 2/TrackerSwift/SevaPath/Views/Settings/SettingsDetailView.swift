import SwiftUI

// MARK: - Settings View (Real Implementation)
struct SettingsDetailView: View {
    @AppStorage("fontSize") private var fontScale: Double = 1.0
    @AppStorage("highContrast") private var highContrast = false
    @AppStorage("reduceMotion") private var reduceMotion = false
    @AppStorage("hapticFeedback") private var hapticFeedback = true
    @AppStorage("voiceInput") private var voiceInputEnabled = true
    @AppStorage("selectedLanguage") private var selectedLanguage = "English"
    @AppStorage("darkMode") private var darkMode = true
    
    @State private var showProfileEdit = false
    @State private var showAbout = false
    @State private var showExportData = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile card
                    profileCard
                    
                    // Accessibility section
                    accessibilitySection
                    
                    // Notifications
                    notificationsSection
                    
                    // Language & Region
                    languageSection
                    
                    // Data & Privacy
                    dataPrivacySection
                    
                    // App section
                    appSection
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("Settings")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .sheet(isPresented: $showProfileEdit) {
                ProfileEditSheet()
            }
            .sheet(isPresented: $showAbout) {
                AboutSheet()
            }
            .sheet(isPresented: $showExportData) {
                ExportDataSheet()
            }
        }
    }
    
    // MARK: - Profile Card
    var profileCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [SevaColors.medication, SevaColors.coach],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                    Text("🧓")
                        .font(.system(size: 32))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Lakshmi Devi")
                        .font(SevaTypography.elderlyHeading)
                        .foregroundColor(.white)
                    Text("68 years • Female • O+")
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(.white.opacity(0.5))
                    HStack(spacing: 8) {
                        ProfileTag(text: "Type 2 Diabetes", color: SevaColors.medication)
                        ProfileTag(text: "Hypertension", color: SevaColors.missed)
                    }
                }
                
                Spacer()
                
                Button {
                    showProfileEdit = true
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(SevaColors.coach)
                }
            }
            
            // Quick stats
            HStack(spacing: 0) {
                ProfileStatPill(label: "Streak", value: "12 days", icon: "flame.fill", color: SevaColors.gamification)
                ProfileStatPill(label: "Score", value: "84/100", icon: "heart.fill", color: SevaColors.taken)
                ProfileStatPill(label: "Active", value: "45 days", icon: "calendar", color: SevaColors.coach)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(SevaColors.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(SevaColors.coach.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Accessibility
    var accessibilitySection: some View {
        SettingsGroup(title: "Accessibility", icon: "accessibility") {
            VStack(spacing: 14) {
                // Font size
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "textformat.size")
                            .foregroundColor(SevaColors.coach)
                        Text("Text Size")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(Int(fontScale * 100))%")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(SevaColors.coach)
                    }
                    
                    HStack(spacing: 14) {
                        Text("A")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.4))
                        Slider(value: $fontScale, in: 0.8...1.6, step: 0.1)
                            .tint(SevaColors.coach)
                        Text("A")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    // Preview
                    Text("Preview: This is how text will appear")
                        .font(.system(size: 16 * fontScale))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(8)
                        .background(Color.white.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                
                Divider().background(Color.white.opacity(0.1))
                
                SettingsToggle(icon: "circle.lefthalf.filled", label: "High Contrast", sublabel: "Increase color contrast for readability", isOn: $highContrast, color: SevaColors.medication)
                
                Divider().background(Color.white.opacity(0.1))
                
                SettingsToggle(icon: "figure.walk.motion", label: "Reduce Motion", sublabel: "Minimize animations throughout the app", isOn: $reduceMotion, color: SevaColors.activity)
                
                Divider().background(Color.white.opacity(0.1))
                
                SettingsToggle(icon: "hand.tap", label: "Haptic Feedback", sublabel: "Vibrate on button presses and interactions", isOn: $hapticFeedback, color: SevaColors.hydration)
                
                Divider().background(Color.white.opacity(0.1))
                
                SettingsToggle(icon: "mic.fill", label: "Voice Input", sublabel: "Enable voice commands for hands-free use", isOn: $voiceInputEnabled, color: SevaColors.gamification)
                
                Divider().background(Color.white.opacity(0.1))
                
                // Button size preview
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "hand.point.up.fill")
                            .foregroundColor(SevaColors.nutrition)
                        Text("Button Size")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    HStack(spacing: 10) {
                        AccessibilityPreviewButton(label: "Normal", size: 44, isSelected: fontScale < 1.2)
                        AccessibilityPreviewButton(label: "Large", size: 52, isSelected: fontScale >= 1.2 && fontScale < 1.4)
                        AccessibilityPreviewButton(label: "Extra", size: 60, isSelected: fontScale >= 1.4)
                    }
                }
            }
        }
    }
    
    // MARK: - Notifications
    var notificationsSection: some View {
        SettingsGroup(title: "Notifications", icon: "bell.fill") {
            VStack(spacing: 12) {
                NotificationRow(icon: "pill.fill", label: "Medication Reminders", sublabel: "Morning & evening alerts", color: SevaColors.medication, enabled: true)
                NotificationRow(icon: "drop.fill", label: "Water Reminders", sublabel: "Every 2 hours", color: SevaColors.hydration, enabled: true)
                NotificationRow(icon: "figure.walk", label: "Activity Nudges", sublabel: "Hourly movement reminders", color: SevaColors.activity, enabled: false)
                NotificationRow(icon: "fork.knife", label: "Meal Logging", sublabel: "After meal times", color: SevaColors.nutrition, enabled: true)
                NotificationRow(icon: "chart.bar.fill", label: "Daily Summary", sublabel: "Evening health score recap", color: SevaColors.records, enabled: true)
                NotificationRow(icon: "person.3.fill", label: "Care Circle", sublabel: "Messages & task updates", color: SevaColors.coach, enabled: true)
                NotificationRow(icon: "figure.fall", label: "Fall Alerts", sublabel: "Always on — cannot be disabled", color: SevaColors.missed, enabled: true, locked: true)
            }
        }
    }
    
    // MARK: - Language
    var languageSection: some View {
        SettingsGroup(title: "Language & Region", icon: "globe") {
            VStack(spacing: 12) {
                LanguageOption(name: "English", nativeName: "English", isSelected: selectedLanguage == "English") {
                    selectedLanguage = "English"
                }
                LanguageOption(name: "Tamil", nativeName: "தமிழ்", isSelected: selectedLanguage == "Tamil") {
                    selectedLanguage = "Tamil"
                }
                LanguageOption(name: "Hindi", nativeName: "हिन्दी", isSelected: selectedLanguage == "Hindi") {
                    selectedLanguage = "Hindi"
                }
                LanguageOption(name: "Telugu", nativeName: "తెలుగు", isSelected: selectedLanguage == "Telugu") {
                    selectedLanguage = "Telugu"
                }
                LanguageOption(name: "Kannada", nativeName: "ಕನ್ನಡ", isSelected: selectedLanguage == "Kannada") {
                    selectedLanguage = "Kannada"
                }
                LanguageOption(name: "Malayalam", nativeName: "മലയാളം", isSelected: selectedLanguage == "Malayalam") {
                    selectedLanguage = "Malayalam"
                }
            }
        }
    }
    
    // MARK: - Data & Privacy
    var dataPrivacySection: some View {
        SettingsGroup(title: "Data & Privacy", icon: "lock.shield.fill") {
            VStack(spacing: 12) {
                SettingsActionRow(icon: "square.and.arrow.up", label: "Export Health Data", sublabel: "Download all your data as CSV/PDF", color: SevaColors.records) {
                    showExportData = true
                }
                
                SettingsActionRow(icon: "icloud.fill", label: "Cloud Backup", sublabel: "Last backup: Today, 10:30 AM", color: SevaColors.hydration) { }
                
                SettingsActionRow(icon: "lock.fill", label: "App Lock", sublabel: "Require Face ID / passcode", color: SevaColors.coach) { }
                
                SettingsActionRow(icon: "eye.slash.fill", label: "Privacy Mode", sublabel: "Hide sensitive info on lock screen", color: SevaColors.pending) { }
            }
        }
    }
    
    // MARK: - App
    var appSection: some View {
        SettingsGroup(title: "About", icon: "info.circle") {
            VStack(spacing: 12) {
                SettingsActionRow(icon: "questionmark.circle", label: "Help & Support", sublabel: "FAQs, tutorials, contact us", color: SevaColors.coach) { }
                
                SettingsActionRow(icon: "star.fill", label: "Rate SevaPath", sublabel: "Your feedback helps us improve", color: SevaColors.gamification) { }
                
                SettingsActionRow(icon: "info.circle", label: "About SevaPath", sublabel: "Version 2.0 • Made with ❤️ for elders", color: SevaColors.medication) {
                    showAbout = true
                }
                
                // App version
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Text("SevaPath 2.0")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.3))
                        Text("Build 2026.02.13 • Swift Playgrounds Edition")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.2))
                    }
                    Spacer()
                }
                .padding(.top, 8)
            }
        }
    }
}

// MARK: - Reusable Components
struct ProfileTag: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

struct ProfileStatPill: View {
    let label: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(color)
                Text(value)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

struct SettingsGroup<Content: View>: View {
    let title: String
    let icon: String
    let content: () -> Content
    
    init(title: String, icon: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(SevaColors.coach)
                Text(title.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(SevaColors.coach)
                    .tracking(1)
            }
            
            content()
        }
        .padding(16)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct SettingsToggle: View {
    let icon: String
    let label: String
    let sublabel: String
    @Binding var isOn: Bool
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                Text(sublabel)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .tint(color)
                .labelsHidden()
        }
    }
}

struct AccessibilityPreviewButton: View {
    let label: String
    let size: CGFloat
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? SevaColors.coach.opacity(0.3) : Color.white.opacity(0.08))
                .overlay(
                    isSelected ? RoundedRectangle(cornerRadius: 10).stroke(SevaColors.coach, lineWidth: 2) : nil
                )
                .frame(height: size)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(isSelected ? SevaColors.coach : .white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

struct NotificationRow: View {
    let icon: String
    let label: String
    let sublabel: String
    let color: Color
    @State var enabled: Bool
    var locked: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                Text(sublabel)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
            
            if locked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.3))
            } else {
                Toggle("", isOn: $enabled)
                    .tint(color)
                    .labelsHidden()
            }
        }
    }
}

struct LanguageOption: View {
    let name: String
    let nativeName: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.system(size: 15, weight: isSelected ? .bold : .medium))
                        .foregroundColor(.white)
                    Text(nativeName)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(SevaColors.taken)
                }
            }
        }
    }
}

struct SettingsActionRow: View {
    let icon: String
    let label: String
    let sublabel: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    Text(sublabel)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.2))
            }
        }
    }
}

// MARK: - Profile Edit Sheet
struct ProfileEditSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = "Lakshmi Devi"
    @State private var age = "68"
    @State private var gender = "Female"
    @State private var bloodType = "O+"
    @State private var height = "155"
    @State private var weight = "62"
    @State private var emergencyPhone = "+91 98765 43210"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Personal") {
                    TextField("Full Name", text: $name)
                    TextField("Age", text: $age)
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                    Picker("Gender", selection: $gender) {
                        Text("Male").tag("Male")
                        Text("Female").tag("Female")
                        Text("Other").tag("Other")
                    }
                    Picker("Blood Type", selection: $bloodType) {
                        ForEach(["A+","A-","B+","B-","AB+","AB-","O+","O-"], id: \.self) { Text($0) }
                    }
                }
                
                Section("Body") {
                    HStack {
                        Text("Height")
                        Spacer()
                        TextField("cm", text: $height)
                            #if os(iOS)
                            .keyboardType(.numberPad)
                            #endif
                            .multilineTextAlignment(.trailing)
                        Text("cm").foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Weight")
                        Spacer()
                        TextField("kg", text: $weight)
                            #if os(iOS)
                            .keyboardType(.numberPad)
                            #endif
                            .multilineTextAlignment(.trailing)
                        Text("kg").foregroundColor(.secondary)
                    }
                }
                
                Section("Emergency Contact") {
                    TextField("Phone", text: $emergencyPhone)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                }
                
                Section {
                    Button("Save Changes") {
                        dismiss()
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Export Data Sheet
struct ExportDataSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var includeVitals = true
    @State private var includeMeds = true
    @State private var includeNutrition = true
    @State private var includeActivity = true
    @State private var format = "PDF"
    @State private var dateRange = "Last 30 days"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Data to Export") {
                    Toggle("Vitals & Symptoms", isOn: $includeVitals)
                    Toggle("Medications", isOn: $includeMeds)
                    Toggle("Nutrition Log", isOn: $includeNutrition)
                    Toggle("Activity & Steps", isOn: $includeActivity)
                }
                
                Section("Format") {
                    Picker("File Format", selection: $format) {
                        Text("PDF").tag("PDF")
                        Text("CSV").tag("CSV")
                        Text("JSON").tag("JSON")
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Date Range") {
                    Picker("Period", selection: $dateRange) {
                        Text("Last 7 days").tag("Last 7 days")
                        Text("Last 30 days").tag("Last 30 days")
                        Text("Last 3 months").tag("Last 3 months")
                        Text("All time").tag("All time")
                    }
                }
                
                Section {
                    Button("Export Data") {
                        dismiss()
                    }
                    
                    HStack {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(SevaColors.taken)
                        Text("Your data is encrypted and only shared when you choose to export.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Export Data")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - About Sheet
struct AboutSheet: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // App logo
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [SevaColors.medication, SevaColors.coach, SevaColors.gamification],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                            Text("🙏")
                                .font(.system(size: 40))
                        }
                        
                        Text("SevaPath")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text("Your Elder Health Companion")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.5))
                        Text("Version 2.0 • Swift Playgrounds Edition")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.3))
                    }
                    .padding(.top, 24)
                    
                    // Mission
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Our Mission")
                            .font(SevaTypography.caregiverHeading)
                            .foregroundColor(.white)
                        Text("SevaPath (சேவை பாதை) means 'Path of Service'. We believe every elder deserves comprehensive, compassionate health monitoring that connects them with their family and doctors seamlessly.")
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(16)
                    .background(SevaColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Features count
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        AboutStat(value: "50+", label: "Swift Files", icon: "swift", color: SevaColors.medication)
                        AboutStat(value: "12", label: "Health Modules", icon: "square.grid.3x3", color: SevaColors.nutrition)
                        AboutStat(value: "6", label: "Languages", icon: "globe", color: SevaColors.coach)
                        AboutStat(value: "∞", label: "Love", icon: "heart.fill", color: SevaColors.missed)
                    }
                    
                    // Tech stack
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Built With")
                            .font(SevaTypography.caregiverHeading)
                            .foregroundColor(.white)
                        
                        HStack(spacing: 8) {
                            TechBadge(text: "SwiftUI")
                            TechBadge(text: "SwiftData")
                            TechBadge(text: "HealthKit")
                            TechBadge(text: "CoreMotion")
                        }
                        HStack(spacing: 8) {
                            TechBadge(text: "Combine")
                            TechBadge(text: "Foundation Models")
                            TechBadge(text: "MVVM")
                        }
                    }
                    .padding(16)
                    .background(SevaColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 16)
            }
            .background(SevaColors.background)
            .navigationTitle("About")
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

struct AboutStat: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct TechBadge: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(SevaColors.coach)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(SevaColors.coach.opacity(0.1))
            .clipShape(Capsule())
    }
}
