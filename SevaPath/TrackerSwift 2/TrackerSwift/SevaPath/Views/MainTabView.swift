import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showVoiceInput = false
    
    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                RoleSwitchingDashboard()
                    .tabItem {
                        Label("Dashboard", systemImage: "heart.text.square.fill")
                    }
                    .tag(0)
                
                MedicationView()
                    .tabItem {
                        Label("Meds", systemImage: "pill.fill")
                    }
                    .tag(1)
                
                NutritionView()
                    .tabItem {
                        Label("Food", systemImage: "fork.knife")
                    }
                    .tag(2)
                
                ActivityView()
                    .tabItem {
                        Label("Activity", systemImage: "figure.walk")
                    }
                    .tag(3)
                
                MoreView()
                    .tabItem {
                        Label("More", systemImage: "ellipsis.circle.fill")
                    }
                    .tag(4)
            }
            .tint(SevaColors.medication)
            
            // Floating Voice Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    VoiceInputButton(
                        isListening: showVoiceInput,
                        action: { showVoiceInput.toggle() },
                        size: 56,
                        color: SevaColors.medication
                    )
                    .padding(.trailing, 20)
                    .padding(.bottom, 80)
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showVoiceInput) {
            VoiceInputSheet()
                .presentationDetents([.medium])
        }
    }
}

// MARK: - More Menu View
struct MoreView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    NavigationLink(destination: HydrationView()) {
                        MoreMenuItem(icon: "drop.fill", title: "Hydration", subtitle: "Track water intake", color: SevaColors.hydration)
                    }
                    
                    NavigationLink(destination: MedicalRecordsView()) {
                        MoreMenuItem(icon: "doc.text.fill", title: "Medical Records", subtitle: "Upload & view reports", color: SevaColors.records)
                    }
                    
                    NavigationLink(destination: AICoachView()) {
                        MoreMenuItem(icon: "brain.head.profile", title: "AI Health Coach", subtitle: "Personalized care plans", color: SevaColors.coach)
                    }
                    
                    NavigationLink(destination: GamificationView()) {
                        MoreMenuItem(icon: "trophy.fill", title: "Achievements", subtitle: "Badges & leaderboard", color: SevaColors.gamification)
                    }
                    
                    NavigationLink(destination: EmergencySOSView()) {
                        MoreMenuItem(icon: "sos", title: "Emergency SOS", subtitle: "Fall detection & Medical ID", color: SevaColors.missed)
                    }
                    
                    NavigationLink(destination: HealthReportsView()) {
                        MoreMenuItem(icon: "chart.line.uptrend.xyaxis", title: "Health Reports", subtitle: "Trends, analytics & PDF export", color: SevaColors.records)
                    }
                    
                    NavigationLink(destination: FamilySharingView()) {
                        MoreMenuItem(icon: "person.3.fill", title: "Care Circle", subtitle: "Family sharing & tasks", color: SevaColors.coach)
                    }
                    
                    NavigationLink(destination: AppointmentsView()) {
                        MoreMenuItem(icon: "calendar.badge.clock", title: "Appointments", subtitle: "Bookings, refills & reminders", color: SevaColors.records)
                    }
                    
                    NavigationLink(destination: SymptomTrackerView()) {
                        MoreMenuItem(icon: "heart.text.square", title: "Health Diary", subtitle: "Symptoms, mood & vitals", color: SevaColors.pending)
                    }
                    
                    NavigationLink(destination: AIModelDownloadView()) {
                        MoreMenuItem(icon: "brain.head.profile", title: "AI Engine", subtitle: "Llama 3.2 — Offline AI", color: SevaColors.coach)
                    }
                    
                    Divider()
                        .background(SevaColors.textTertiary)
                    
                    NavigationLink(destination: SettingsDetailView()) {
                        MoreMenuItem(icon: "gearshape.fill", title: "Settings", subtitle: "Accessibility, profile & privacy", color: SevaColors.textSecondary)
                    }
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("More")
        }
    }
}

struct MoreMenuItem: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(SevaColors.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(SevaColors.textTertiary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(SevaColors.cardBackground)
        )
    }
}

// MARK: - Voice Input Sheet
struct VoiceInputSheet: View {
    @State private var voiceService = VoiceService.shared
    @Environment(\.dismiss) var dismiss
    @State private var selectedSuggestion: String? = nil
    
    let suggestions = [
        "I took my sugar medicine",
        "I ate 2 idlis for breakfast",
        "I drank 1 glass of water",
        "I walked for 10 minutes",
        "How am I doing today?"
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                SevaColors.background.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Status
                    Text(voiceService.isListening ? "Listening..." : "Tap mic or try a suggestion")
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.textSecondary)
                    
                    // Transcribed text
                    if !voiceService.transcribedText.isEmpty {
                        Text(voiceService.transcribedText)
                            .font(SevaTypography.elderlyBody)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(SevaColors.surfaceElevated)
                            .cornerRadius(16)
                    }
                    
                    // Mic button
                    VoiceInputButton(
                        isListening: voiceService.isListening,
                        action: {
                            if voiceService.isListening {
                                voiceService.isListening = false
                            } else {
                                voiceService.isListening = true
                            }
                        },
                        size: 80,
                        color: SevaColors.medication
                    )
                    
                    // Quick Suggestions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Try saying:")
                            .font(SevaTypography.caregiverCaption)
                            .foregroundColor(SevaColors.textTertiary)
                        
                        ForEach(suggestions, id: \.self) { suggestion in
                            Button {
                                voiceService.simulateVoiceInput(suggestion)
                            } label: {
                                HStack {
                                    Image(systemName: "text.bubble")
                                        .foregroundColor(SevaColors.medication)
                                    Text(suggestion)
                                        .font(SevaTypography.caregiverBody)
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding(12)
                                .background(SevaColors.surfaceElevated)
                                .cornerRadius(12)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Voice Input")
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

// MARK: - Settings Placeholder
struct SettingsView: View {
    @State private var selectedLanguage: AppLanguage = .tamil
    @State private var notificationsEnabled = true
    @State private var voiceEnabled = true
    @State private var elderlyMode = true
    
    var body: some View {
        Form {
            Section("Profile") {
                HStack {
                    Text("Name")
                    Spacer()
                    Text("Lakshmi Devi").foregroundColor(.secondary)
                }
                HStack {
                    Text("Age")
                    Spacer()
                    Text("68").foregroundColor(.secondary)
                }
            }
            
            Section("Language") {
                Picker("App Language", selection: $selectedLanguage) {
                    ForEach(AppLanguage.allCases, id: \.self) { lang in
                        Text(lang.rawValue).tag(lang)
                    }
                }
            }
            
            Section("Preferences") {
                Toggle("Elderly Mode (Large Text)", isOn: $elderlyMode)
                Toggle("Voice Input Enabled", isOn: $voiceEnabled)
                Toggle("Notifications", isOn: $notificationsEnabled)
            }
            
            Section("Health Goals") {
                HStack {
                    Text("Daily Calories")
                    Spacer()
                    Text("1,600 kcal").foregroundColor(.secondary)
                }
                HStack {
                    Text("Carb Limit")
                    Spacer()
                    Text("150g").foregroundColor(.secondary)
                }
                HStack {
                    Text("Step Target")
                    Spacer()
                    Text("5,000 steps").foregroundColor(.secondary)
                }
                HStack {
                    Text("Water Target")
                    Spacer()
                    Text("2.0 L").foregroundColor(.secondary)
                }
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("2.0.0 (Beta)").foregroundColor(.secondary)
                }
                HStack {
                    Text("Build")
                    Spacer()
                    Text("Swift Playgrounds").foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Settings")
    }
}
