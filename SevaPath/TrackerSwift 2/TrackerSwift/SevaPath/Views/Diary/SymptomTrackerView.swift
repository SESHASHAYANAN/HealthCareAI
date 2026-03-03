import SwiftUI

struct SymptomTrackerView: View {
    @State private var selectedTab: DiaryTab = .today
    @State private var showLogSymptom = false
    @State private var todayMood: MoodLevel? = .good
    @State private var todaySleep: SleepQuality? = .fair
    @State private var todayPain: Int = 3
    @State private var todayEnergy: Int = 6
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Daily check-in card
                    dailyCheckInCard
                    
                    // Tab selector
                    diaryTabSelector
                    
                    switch selectedTab {
                    case .today:
                        todaySection
                    case .symptoms:
                        symptomsSection
                    case .trends:
                        trendsSection
                    case .journal:
                        journalSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 80)
            }
            .background(SevaColors.background)
            .navigationTitle("Health Diary")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showLogSymptom = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(SevaColors.coach)
                    }
                }
            }
            .sheet(isPresented: $showLogSymptom) {
                LogSymptomSheet()
            }
        }
    }
    
    // MARK: - Daily Check-In
    var dailyCheckInCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Check-In")
                        .font(SevaTypography.elderlyHeading)
                        .foregroundColor(.white)
                    Text("How are you feeling today?")
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(.white.opacity(0.5))
                }
                Spacer()
                Text("Feb 13")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(SevaColors.coach)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(SevaColors.coach.opacity(0.15))
                    .clipShape(Capsule())
            }
            
            // Mood selector
            VStack(alignment: .leading, spacing: 8) {
                Text("MOOD")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white.opacity(0.4))
                    .tracking(1)
                
                HStack(spacing: 0) {
                    ForEach(MoodLevel.allCases, id: \.self) { mood in
                        Button {
                            withAnimation(.spring(response: 0.3)) { todayMood = mood }
                        } label: {
                            VStack(spacing: 4) {
                                Text(mood.emoji)
                                    .font(.system(size: todayMood == mood ? 32 : 24))
                                Text(mood.rawValue)
                                    .font(.system(size: 11, weight: todayMood == mood ? .bold : .regular))
                                    .foregroundColor(todayMood == mood ? mood.color : .white.opacity(0.4))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                todayMood == mood ?
                                RoundedRectangle(cornerRadius: 12).fill(mood.color.opacity(0.15)) :
                                RoundedRectangle(cornerRadius: 12).fill(Color.clear)
                            )
                        }
                    }
                }
            }
            
            // Pain & Energy sliders
            HStack(spacing: 14) {
                QuickSlider(label: "Pain", value: $todayPain, maxVal: 10, lowColor: SevaColors.taken, highColor: SevaColors.missed, icon: "bolt.fill")
                QuickSlider(label: "Energy", value: $todayEnergy, maxVal: 10, lowColor: SevaColors.missed, highColor: SevaColors.taken, icon: "battery.100.bolt")
            }
            
            // Sleep quality
            VStack(alignment: .leading, spacing: 8) {
                Text("SLEEP QUALITY")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white.opacity(0.4))
                    .tracking(1)
                
                HStack(spacing: 8) {
                    ForEach(SleepQuality.allCases, id: \.self) { quality in
                        Button {
                            withAnimation(.spring(response: 0.3)) { todaySleep = quality }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: quality.icon)
                                    .font(.system(size: 14))
                                Text(quality.rawValue)
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .foregroundColor(todaySleep == quality ? .white : .white.opacity(0.4))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(todaySleep == quality ? quality.color.opacity(0.3) : Color.white.opacity(0.06))
                            )
                        }
                    }
                }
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
    
    // MARK: - Tab Selector
    var diaryTabSelector: some View {
        HStack(spacing: 0) {
            ForEach(DiaryTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedTab = tab }
                } label: {
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: selectedTab == tab ? .bold : .medium))
                        .foregroundColor(selectedTab == tab ? .white : .white.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedTab == tab ?
                            AnyShapeStyle(SevaColors.coach.opacity(0.2)) :
                            AnyShapeStyle(Color.clear)
                        )
                }
            }
        }
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Today
    var todaySection: some View {
        VStack(spacing: 12) {
            // Active symptoms
            SectionHeader(title: "Active Symptoms", icon: "staroflife.fill")
            
            ForEach(SymptomEntry.todaySymptoms) { symptom in
                SymptomCard(symptom: symptom)
            }
            
            // Vitals
            SectionHeader(title: "Today's Vitals", icon: "heart.fill")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                VitalCard(label: "Blood Pressure", value: "138/82", unit: "mmHg", icon: "heart.fill", color: SevaColors.missed, trend: "↓ 4")
                VitalCard(label: "Blood Sugar", value: "118", unit: "mg/dL", icon: "drop.fill", color: SevaColors.nutrition, trend: "↓ 14")
                VitalCard(label: "Heart Rate", value: "72", unit: "bpm", icon: "waveform.path.ecg", color: SevaColors.activity, trend: "—")
                VitalCard(label: "SpO2", value: "97", unit: "%", icon: "lungs.fill", color: SevaColors.hydration, trend: "—")
            }
            
            // Notes
            SectionHeader(title: "Today's Notes", icon: "note.text")
            
            VStack(alignment: .leading, spacing: 8) {
                NoteEntry(time: "9:00 AM", text: "Mild knee pain after morning walk. Applied balm.")
                NoteEntry(time: "1:00 PM", text: "Felt slightly dizzy after lunch. Had extra water.")
                NoteEntry(time: "4:30 PM", text: "Nap for 30 min. Feeling better now.")
            }
            .padding(14)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
    
    // MARK: - Symptoms
    var symptomsSection: some View {
        VStack(spacing: 14) {
            // Common symptoms grid
            SectionHeader(title: "Quick Log", icon: "hand.tap.fill")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(CommonSymptom.allSymptoms) { symptom in
                    QuickSymptomButton(symptom: symptom)
                }
            }
            
            // Symptom history
            SectionHeader(title: "Recent Symptoms", icon: "clock.fill")
            
            ForEach(SymptomEntry.recentHistory) { symptom in
                SymptomCard(symptom: symptom)
            }
        }
    }
    
    // MARK: - Trends
    var trendsSection: some View {
        VStack(spacing: 14) {
            // Mood trend
            TrendRow(title: "Mood (7 days)", values: [3, 4, 3, 5, 4, 4, 5], labels: ["M","T","W","T","F","S","S"],
                    emojis: ["😐","😊","😐","😄","😊","😊","😄"], color: SevaColors.gamification)
            
            // Pain trend
            TrendRow(title: "Pain Level (7 days)", values: [5, 4, 6, 3, 4, 3, 3], labels: ["M","T","W","T","F","S","S"],
                    emojis: nil, color: SevaColors.missed)
            
            // Energy trend
            TrendRow(title: "Energy Level (7 days)", values: [5, 6, 4, 7, 6, 7, 6], labels: ["M","T","W","T","F","S","S"],
                    emojis: nil, color: SevaColors.activity)
            
            // Sleep trend
            TrendRow(title: "Sleep Quality (7 days)", values: [3, 2, 4, 3, 4, 5, 4], labels: ["M","T","W","T","F","S","S"],
                    emojis: nil, color: SevaColors.hydration)
            
            // AI insight
            InsightBubble(
                icon: "brain.head.profile",
                text: "Pain levels decrease on days with 3,000+ steps. Activity days also show better mood and sleep scores. Keep up the morning walks!",
                color: SevaColors.coach
            )
        }
    }
    
    // MARK: - Journal
    var journalSection: some View {
        VStack(spacing: 12) {
            ForEach(JournalEntry.sampleEntries) { entry in
                JournalCard(entry: entry)
            }
            
            Button { } label: {
                HStack {
                    Image(systemName: "square.and.pencil")
                    Text("Write Today's Entry")
                }
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(SevaColors.coach)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(SevaColors.coach.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}

// MARK: - Enums
enum DiaryTab: String, CaseIterable {
    case today = "Today"
    case symptoms = "Symptoms"
    case trends = "Trends"
    case journal = "Journal"
}

enum MoodLevel: String, CaseIterable {
    case terrible = "Bad"
    case poor = "Low"
    case okay = "OK"
    case good = "Good"
    case great = "Great"
    
    var emoji: String {
        switch self {
        case .terrible: return "😢"
        case .poor: return "😔"
        case .okay: return "😐"
        case .good: return "😊"
        case .great: return "😄"
        }
    }
    
    var color: Color {
        switch self {
        case .terrible: return SevaColors.missed
        case .poor: return SevaColors.pending
        case .okay: return .white
        case .good: return SevaColors.taken
        case .great: return SevaColors.gamification
        }
    }
}

enum SleepQuality: String, CaseIterable {
    case poor = "Poor"
    case fair = "Fair"
    case good = "Good"
    case excellent = "Great"
    
    var icon: String {
        switch self {
        case .poor: return "moon.zzz"
        case .fair: return "moon"
        case .good: return "moon.stars"
        case .excellent: return "sparkles"
        }
    }
    
    var color: Color {
        switch self {
        case .poor: return SevaColors.missed
        case .fair: return SevaColors.pending
        case .good: return SevaColors.hydration
        case .excellent: return SevaColors.taken
        }
    }
}

// MARK: - Data Models
struct SymptomEntry: Identifiable {
    let id = UUID()
    let name: String
    let severity: Int // 1-10
    let time: String
    let date: String
    let note: String
    let icon: String
    let color: Color
    
    var severityLabel: String {
        if severity <= 3 { return "Mild" }
        if severity <= 6 { return "Moderate" }
        return "Severe"
    }
    
    static var todaySymptoms: [SymptomEntry] {
        [
            SymptomEntry(name: "Knee Pain", severity: 4, time: "9:00 AM", date: "Today", note: "After morning walk, left knee", icon: "figure.walk", color: SevaColors.activity),
            SymptomEntry(name: "Dizziness", severity: 3, time: "1:15 PM", date: "Today", note: "Post-lunch, lasted 5 minutes", icon: "tornado", color: SevaColors.pending),
            SymptomEntry(name: "Mild Headache", severity: 2, time: "3:00 PM", date: "Today", note: "May be dehydration", icon: "brain", color: SevaColors.hydration),
        ]
    }
    
    static var recentHistory: [SymptomEntry] {
        [
            SymptomEntry(name: "Joint Stiffness", severity: 5, time: "7:00 AM", date: "Yesterday", note: "Morning stiffness, improved after walk", icon: "figure.stand", color: SevaColors.activity),
            SymptomEntry(name: "Heartburn", severity: 3, time: "9:30 PM", date: "Yesterday", note: "After heavy dinner", icon: "flame", color: SevaColors.nutrition),
            SymptomEntry(name: "Fatigue", severity: 6, time: "2:00 PM", date: "Feb 11", note: "Unusually tired, poor sleep night before", icon: "battery.25", color: SevaColors.missed),
            SymptomEntry(name: "Knee Pain", severity: 5, time: "10:00 AM", date: "Feb 10", note: "After stairs, both knees", icon: "figure.walk", color: SevaColors.activity),
        ]
    }
}

struct CommonSymptom: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    
    static var allSymptoms: [CommonSymptom] {
        [
            CommonSymptom(name: "Headache", icon: "brain", color: SevaColors.missed),
            CommonSymptom(name: "Knee Pain", icon: "figure.walk", color: SevaColors.activity),
            CommonSymptom(name: "Dizziness", icon: "tornado", color: SevaColors.pending),
            CommonSymptom(name: "Fatigue", icon: "battery.25", color: SevaColors.nutrition),
            CommonSymptom(name: "Nausea", icon: "stomach", color: SevaColors.hydration),
            CommonSymptom(name: "Back Pain", icon: "figure.stand", color: SevaColors.medication),
            CommonSymptom(name: "Chest Pain", icon: "heart.fill", color: SevaColors.missed),
            CommonSymptom(name: "Breathless", icon: "lungs.fill", color: SevaColors.coach),
            CommonSymptom(name: "Numbness", icon: "hand.raised", color: SevaColors.records),
        ]
    }
}

struct JournalEntry: Identifiable {
    let id = UUID()
    let date: String
    let mood: MoodLevel
    let painLevel: Int
    let sleepQuality: SleepQuality
    let text: String
    let symptoms: [String]
    
    static var sampleEntries: [JournalEntry] {
        [
            JournalEntry(date: "Today, Feb 13", mood: .good, painLevel: 3, sleepQuality: .fair,
                         text: "Good day overall. Knee acted up after the walk but feeling better now. Sugar levels improving with the new diet.",
                         symptoms: ["Knee Pain", "Dizziness"]),
            JournalEntry(date: "Yesterday, Feb 12", mood: .okay, painLevel: 5, sleepQuality: .poor,
                         text: "Couldn't sleep well — joint stiffness kept me up. Ravi gave warm compress which helped. Heartburn after dinner.",
                         symptoms: ["Joint Stiffness", "Heartburn"]),
            JournalEntry(date: "Feb 11, Tuesday", mood: .good, painLevel: 2, sleepQuality: .good,
                         text: "Wonderful day! Went to temple with Priya. Walked 3,200 steps — my best this week. Dr. Ramesh called and said HbA1c is improving.",
                         symptoms: []),
            JournalEntry(date: "Feb 10, Monday", mood: .poor, painLevel: 6, sleepQuality: .fair,
                         text: "Bad knee day. Both knees hurt after going up stairs at temple. Need to take the ramp next time. Took Crocin for pain.",
                         symptoms: ["Knee Pain", "Fatigue"]),
        ]
    }
}

// MARK: - Supporting Views
struct QuickSlider: View {
    let label: String
    @Binding var value: Int
    let maxVal: Int
    let lowColor: Color
    let highColor: Color
    let icon: String
    
    var currentColor: Color {
        let ratio = Double(value) / Double(maxVal)
        return ratio > 0.5 ? highColor : lowColor
    }
    
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundColor(currentColor)
                Text(label)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
                    .tracking(0.5)
                Spacer()
                Text("\(value)/\(maxVal)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(currentColor)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(currentColor)
                        .frame(width: geo.size.width * Double(value) / Double(maxVal))
                }
            }
            .frame(height: 8)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        // Simplified — would use geometry in real app
                    }
            )
            
            HStack {
                Button { if value > 0 { value -= 1 } } label: {
                    Image(systemName: "minus.circle")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.3))
                }
                Spacer()
                Button { if value < maxVal { value += 1 } } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.3))
                }
            }
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct SymptomCard: View {
    let symptom: SymptomEntry
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(symptom.color.opacity(0.15))
                    .frame(width: 42, height: 42)
                Image(systemName: symptom.icon)
                    .font(.system(size: 18))
                    .foregroundColor(symptom.color)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(symptom.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text(symptom.severityLabel)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(symptom.severity <= 3 ? SevaColors.taken : (symptom.severity <= 6 ? SevaColors.pending : SevaColors.missed))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background((symptom.severity <= 3 ? SevaColors.taken : (symptom.severity <= 6 ? SevaColors.pending : SevaColors.missed)).opacity(0.15))
                        .clipShape(Capsule())
                }
                Text(symptom.note)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(1)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(symptom.time)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                Text(symptom.date)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.3))
                
                // Severity dots
                HStack(spacing: 2) {
                    ForEach(1...10, id: \.self) { i in
                        Circle()
                            .fill(i <= symptom.severity ? symptom.color : Color.white.opacity(0.1))
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct VitalCard: View {
    let label: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    let trend: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(color)
                Spacer()
                Text(trend)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(trend.contains("↓") ? SevaColors.taken : (trend.contains("↑") ? SevaColors.missed : .white.opacity(0.3)))
            }
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text("\(label) (\(unit))")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
                .lineLimit(1)
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct NoteEntry: View {
    let time: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(time)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(SevaColors.coach)
                .frame(width: 65, alignment: .leading)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
        }
    }
}

struct QuickSymptomButton: View {
    let symptom: CommonSymptom
    @State private var tapped = false
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3)) { tapped.toggle() }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symptom.icon)
                    .font(.system(size: 20))
                    .foregroundColor(tapped ? .white : symptom.color)
                Text(symptom.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(tapped ? .white : .white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(tapped ? symptom.color.opacity(0.3) : SevaColors.cardBackground)
                    .overlay(
                        tapped ? RoundedRectangle(cornerRadius: 14).stroke(symptom.color.opacity(0.5), lineWidth: 1) : nil
                    )
            )
        }
    }
}

struct TrendRow: View {
    let title: String
    let values: [Int]
    let labels: [String]
    let emojis: [String]?
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(SevaTypography.caregiverHeading)
                .foregroundColor(.white)
            
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(values.enumerated()), id: \.offset) { i, val in
                    VStack(spacing: 4) {
                        if let emojis = emojis {
                            Text(emojis[i])
                                .font(.system(size: 16))
                        } else {
                            Text("\(val)")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(color.opacity(0.3 + Double(val) * 0.07))
                            .frame(height: CGFloat(val) * 8)
                        
                        Text(labels[i])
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

struct JournalCard: View {
    let entry: JournalEntry
    @State private var expanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text(entry.date)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text(entry.mood.emoji)
                    .font(.system(size: 20))
                
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 10))
                    Text("\(entry.painLevel)")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(entry.painLevel <= 3 ? SevaColors.taken : SevaColors.pending)
                
                Image(systemName: entry.sleepQuality.icon)
                    .font(.system(size: 14))
                    .foregroundColor(entry.sleepQuality.color)
            }
            
            // Text
            Text(entry.text)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .lineLimit(expanded ? nil : 2)
            
            if !entry.text.isEmpty {
                Button {
                    withAnimation { expanded.toggle() }
                } label: {
                    Text(expanded ? "Show less" : "Read more")
                        .font(.system(size: 13))
                        .foregroundColor(SevaColors.coach)
                }
            }
            
            // Symptom tags
            if !entry.symptoms.isEmpty {
                HStack(spacing: 6) {
                    ForEach(entry.symptoms, id: \.self) { symptom in
                        Text(symptom)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(SevaColors.pending)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(SevaColors.pending.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(14)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Log Symptom Sheet
struct LogSymptomSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedSymptom = ""
    @State private var severity = 5
    @State private var note = ""
    @State private var bodyArea = "General"
    
    let bodyAreas = ["Head", "Chest", "Abdomen", "Back", "Left Leg", "Right Leg", "Left Arm", "Right Arm", "General"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Symptom") {
                    TextField("What are you feeling?", text: $selectedSymptom)
                    
                    Picker("Body Area", selection: $bodyArea) {
                        ForEach(bodyAreas, id: \.self) { Text($0) }
                    }
                }
                
                Section("Severity (1-10)") {
                    HStack {
                        Text("Mild")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                        Slider(value: Binding(
                            get: { Double(severity) },
                            set: { severity = Int($0) }
                        ), in: 1...10, step: 1)
                        .tint(severity <= 3 ? .green : (severity <= 6 ? .orange : .red))
                        Text("Severe")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    
                    Text("Level: \(severity)/10 — \(severity <= 3 ? "Mild" : (severity <= 6 ? "Moderate" : "Severe"))")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(severity <= 3 ? .green : (severity <= 6 ? .orange : .red))
                }
                
                Section("Notes") {
                    TextEditor(text: $note)
                        .frame(height: 80)
                }
                
                Section("Triggers") {
                    HStack(spacing: 8) {
                        TriggerChip(label: "After Food")
                        TriggerChip(label: "After Walk")
                        TriggerChip(label: "Morning")
                        TriggerChip(label: "Stress")
                    }
                }
                
                Section {
                    Button("Log Symptom") {
                        dismiss()
                    }
                    .disabled(selectedSymptom.isEmpty)
                }
            }
            .navigationTitle("Log Symptom")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct TriggerChip: View {
    let label: String
    @State private var selected = false
    
    var body: some View {
        Button {
            selected.toggle()
        } label: {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(selected ? .white : .secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(selected ? SevaColors.coach.opacity(0.3) : Color.secondary.opacity(0.15))
                .clipShape(Capsule())
        }
    }
}
