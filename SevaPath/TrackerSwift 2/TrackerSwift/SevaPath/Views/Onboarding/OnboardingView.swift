import SwiftUI
import SwiftData

struct OnboardingView: View {
    @State private var vm = OnboardingViewModel()
    @Environment(\.modelContext) private var modelContext
    @Binding var isOnboardingComplete: Bool
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "#0A0E21"),
                    Color(hex: "#1A1A3E"),
                    Color(hex: "#0D1B2A")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress bar (hidden on welcome/complete)
                if vm.currentStep != .welcome && vm.currentStep != .complete {
                    OnboardingProgressBar(progress: vm.progress, currentStep: vm.currentStep)
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                }
                
                // Content
                TabView(selection: $vm.currentStep) {
                    WelcomeStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.welcome)
                    
                    LanguageStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.language)
                    
                    ProfileStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.profile)
                    
                    ConditionsStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.conditions)
                    
                    MedicationsStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.medications)
                    
                    GoalsStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.goals)
                    
                    PermissionsStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.permissions)
                    
                    CompleteStep(vm: vm)
                        .tag(OnboardingViewModel.OnboardingStep.complete)
                }
                #if os(iOS)
                .tabViewStyle(.page(indexDisplayMode: .never))
                #endif
                .animation(.easeInOut(duration: 0.3), value: vm.currentStep)
                
                // Navigation buttons
                if vm.currentStep != .welcome && vm.currentStep != .complete {
                    OnboardingNavButtons(vm: vm)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                }
            }
        }
        .onChange(of: vm.isComplete) { _, complete in
            if complete {
                let user = vm.buildUser()
                modelContext.insert(user)
                try? modelContext.save()
                isOnboardingComplete = true
            }
        }
    }
}

// MARK: - Progress Bar
struct OnboardingProgressBar: View {
    let progress: Double
    let currentStep: OnboardingViewModel.OnboardingStep
    
    var body: some View {
        VStack(spacing: 8) {
            // Step dots
            HStack(spacing: 4) {
                ForEach(1...6, id: \.self) { step in
                    Capsule()
                        .fill(step <= currentStep.rawValue ? SevaColors.medication : Color.white.opacity(0.2))
                        .frame(height: 4)
                        .animation(.spring(response: 0.4), value: currentStep)
                }
            }
            
            // Step label
            Text("\(currentStep.title)")
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.6))
        }
    }
}

// MARK: - Navigation Buttons
struct OnboardingNavButtons: View {
    @Bindable var vm: OnboardingViewModel
    
    var body: some View {
        HStack(spacing: 16) {
            // Back button
            Button {
                withAnimation { vm.previousStep() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(SevaTypography.elderlyBody)
                .foregroundStyle(.white.opacity(0.7))
                .frame(height: 56)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            // Next button
            Button {
                withAnimation { vm.nextStep() }
            } label: {
                HStack(spacing: 6) {
                    Text(vm.currentStep == .permissions ? "Finish" : "Next")
                    Image(systemName: "chevron.right")
                }
                .font(SevaTypography.elderlyBody.bold())
                .foregroundStyle(.white)
                .frame(height: 56)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: vm.canProceed ? [SevaColors.medication, SevaColors.medication.opacity(0.8)] : [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(!vm.canProceed)
        }
    }
}

// MARK: - Step 1: Welcome
struct WelcomeStep: View {
    @Bindable var vm: OnboardingViewModel
    @State private var showLogo = false
    @State private var showTitle = false
    @State private var showSubtitle = false
    @State private var showButton = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Animated logo
            ZStack {
                // Outer glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [SevaColors.medication.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 40,
                            endRadius: 120
                        )
                    )
                    .frame(width: 240, height: 240)
                    .scaleEffect(showLogo ? 1 : 0.5)
                
                // Inner circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [SevaColors.medication, SevaColors.activity],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .overlay {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(.white)
                    }
                    .shadow(color: SevaColors.medication.opacity(0.5), radius: 20)
                    .scaleEffect(showLogo ? 1 : 0)
            }
            .opacity(showLogo ? 1 : 0)
            
            VStack(spacing: 12) {
                Text("SevaPath")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.white.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(showTitle ? 1 : 0)
                    .offset(y: showTitle ? 0 : 20)
                
                Text("Your Complete Health Companion")
                    .font(SevaTypography.elderlyBody)
                    .foregroundColor(.white.opacity(0.7))
                    .opacity(showSubtitle ? 1 : 0)
                    .offset(y: showSubtitle ? 0 : 10)
            }
            
            // Feature highlights
            VStack(spacing: 16) {
                FeatureRow(icon: "pill.fill", text: "Smart Medication Tracking", color: SevaColors.medication)
                FeatureRow(icon: "fork.knife", text: "AI-Powered Nutrition", color: SevaColors.nutrition)
                FeatureRow(icon: "figure.walk", text: "Gentle Activity Plans", color: SevaColors.activity)
                FeatureRow(icon: "brain.head.profile", text: "Personal Health Coach", color: SevaColors.coach)
            }
            .padding(.horizontal, 40)
            .opacity(showSubtitle ? 1 : 0)
            
            Spacer()
            
            // Get Started button
            Button {
                withAnimation { vm.nextStep() }
            } label: {
                Text("Get Started")
                    .font(SevaTypography.elderlyBody.bold())
                    .foregroundColor(.white)
                    .frame(height: 60)
                    .frame(maxWidth: .infinity)
                    .background(
                        LinearGradient(
                            colors: [SevaColors.medication, SevaColors.activity],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: SevaColors.medication.opacity(0.4), radius: 12)
                    .padding(.horizontal, 32)
            }
            .opacity(showButton ? 1 : 0)
            .offset(y: showButton ? 0 : 30)
            
            Text("Takes less than 2 minutes")
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.4))
                .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8).delay(0.2)) { showLogo = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) { showTitle = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.9)) { showSubtitle = true }
            withAnimation(.easeOut(duration: 0.5).delay(1.3)) { showButton = true }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 32)
            
            Text(text)
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
        }
    }
}

// MARK: - Step 2: Language
struct LanguageStep: View {
    @Bindable var vm: OnboardingViewModel
    
    let languages: [(AppLanguage, String, String)] = [
        (.tamil, "🇮🇳", "தமிழ்"),
        (.hindi, "🇮🇳", "हिन्दी"),
        (.english, "🇬🇧", "English"),
        (.kannada, "🇮🇳", "ಕನ್ನಡ"),
        (.telugu, "🇮🇳", "తెలుగు"),
    ]
    
    var body: some View {
        VStack(spacing: 24) {
            StepHeader(icon: "globe", title: "Choose Language", subtitle: "Select your preferred language for the app")
            
            VStack(spacing: 12) {
                ForEach(languages, id: \.0) { lang, flag, native in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            vm.selectedLanguage = lang
                        }
                    } label: {
                        HStack(spacing: 16) {
                            Text(flag)
                                .font(.system(size: 36))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(lang.rawValue)
                                    .font(SevaTypography.elderlyBody)
                                    .foregroundColor(.white)
                                Text(native)
                                    .font(SevaTypography.elderlyCaption)
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            
                            Spacer()
                            
                            if vm.selectedLanguage == lang {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(SevaColors.taken)
                                    .transition(.scale)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(vm.selectedLanguage == lang ? SevaColors.taken.opacity(0.15) : Color.white.opacity(0.06))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(vm.selectedLanguage == lang ? SevaColors.taken.opacity(0.5) : Color.clear, lineWidth: 2)
                                )
                        )
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
    }
}

// MARK: - Step 3: Profile
struct ProfileStep: View {
    @Bindable var vm: OnboardingViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                StepHeader(icon: "person.fill", title: "Your Profile", subtitle: "Help us personalize your experience")
                
                VStack(spacing: 20) {
                    // Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                        
                        TextField("Enter your name", text: $vm.name)
                            .font(SevaTypography.elderlyBody)
                            .foregroundColor(.white)
                            .padding(16)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
                            )
                    }
                    
                    // Age
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Age: \(vm.age) years")
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                        
                        Slider(value: Binding(
                            get: { Double(vm.age) },
                            set: { vm.age = Int($0) }
                        ), in: 18...100, step: 1)
                        .tint(SevaColors.medication)
                    }
                    
                    // Gender
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Gender")
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                        
                        HStack(spacing: 12) {
                            GenderButton(label: "Female", emoji: "👩", isSelected: vm.gender == "Female") {
                                vm.gender = "Female"
                            }
                            GenderButton(label: "Male", emoji: "👨", isSelected: vm.gender == "Male") {
                                vm.gender = "Male"
                            }
                            GenderButton(label: "Other", emoji: "🧑", isSelected: vm.gender == "Other") {
                                vm.gender = "Other"
                            }
                        }
                    }
                    
                    // Weight & Height
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Weight (kg)")
                                .font(SevaTypography.elderlyCaption)
                                .foregroundColor(.white.opacity(0.6))
                            
                            TextField("55", value: $vm.weight, format: .number)
                                .font(SevaTypography.elderlyBody)
                                .foregroundColor(.white)
                                #if os(iOS)
                                .keyboardType(.decimalPad)
                                #endif
                                .padding(16)
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Height (cm)")
                                .font(SevaTypography.elderlyCaption)
                                .foregroundColor(.white.opacity(0.6))
                            
                            TextField("155", value: $vm.height, format: .number)
                                .font(SevaTypography.elderlyBody)
                                .foregroundColor(.white)
                                #if os(iOS)
                                .keyboardType(.decimalPad)
                                #endif
                                .padding(16)
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    
                    // Diet
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Diet Preference")
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(DietType.allCases, id: \.self) { diet in
                                Button {
                                    vm.selectedDiet = diet
                                } label: {
                                    Text(diet.rawValue)
                                        .font(SevaTypography.elderlyCaption)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(vm.selectedDiet == diet ? SevaColors.nutrition.opacity(0.2) : Color.white.opacity(0.06))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(vm.selectedDiet == diet ? SevaColors.nutrition.opacity(0.6) : Color.clear, lineWidth: 1.5)
                                                )
                                        )
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

struct GenderButton: View {
    let label: String
    let emoji: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(emoji)
                    .font(.system(size: 32))
                Text(label)
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? SevaColors.medication.opacity(0.2) : Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? SevaColors.medication.opacity(0.6) : Color.clear, lineWidth: 1.5)
                    )
            )
        }
    }
}

// MARK: - Step 4: Conditions
struct ConditionsStep: View {
    @Bindable var vm: OnboardingViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                StepHeader(icon: "stethoscope", title: "Health Conditions", subtitle: "Select any conditions — we'll personalize your care")
                
                VStack(spacing: 10) {
                    ForEach(MedicalCondition.allCases, id: \.self) { condition in
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                vm.toggleCondition(condition)
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: conditionIcon(condition))
                                    .font(.system(size: 22))
                                    .foregroundColor(vm.selectedConditions.contains(condition) ? SevaColors.medication : .white.opacity(0.5))
                                    .frame(width: 32)
                                
                                Text(condition.rawValue)
                                    .font(SevaTypography.elderlyBody)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                if vm.selectedConditions.contains(condition) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(SevaColors.taken)
                                        .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(vm.selectedConditions.contains(condition) ? SevaColors.taken.opacity(0.1) : Color.white.opacity(0.06))
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Allergies section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Allergies (Optional)")
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 24)
                    
                    HStack(spacing: 10) {
                        TextField("E.g., Penicillin", text: $vm.allergyInput)
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white)
                            .padding(14)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button { vm.addAllergy() } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(SevaColors.medication)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    if !vm.allergies.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(vm.allergies, id: \.self) { allergy in
                                HStack(spacing: 4) {
                                    Text(allergy)
                                        .font(SevaTypography.elderlyCaption)
                                        .foregroundColor(.white)
                                    Button { vm.removeAllergy(allergy) } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.1)))
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
        }
    }
    
    func conditionIcon(_ condition: MedicalCondition) -> String {
        switch condition {
        case .diabetes: return "drop.fill"
        case .hypertension: return "heart.fill"
        case .arthritis: return "figure.walk"
        case .osteopenia: return "figure.stand"
        case .ckd: return "kidneys.fill"
        case .heartDisease: return "heart.text.square"
        case .asthma: return "lungs.fill"
        case .thyroid: return "bolt.heart.fill"
        case .vitaminDDeficiency: return "sun.max.fill"
        case .cholesterol: return "waveform.path.ecg"
        }
    }
}

// MARK: - Flow Layout (for tags)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        
        return (positions, CGSize(width: maxWidth, height: y + rowHeight))
    }
}

// MARK: - Step 5: Medications
struct MedicationsStep: View {
    @Bindable var vm: OnboardingViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                StepHeader(icon: "pill.fill", title: "Your Medications", subtitle: "We've suggested medications based on your conditions")
                
                VStack(spacing: 10) {
                    ForEach(vm.suggestedMedications) { med in
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                vm.toggleMedication(med.name)
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Text(med.emoji)
                                    .font(.system(size: 28))
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(med.name)
                                        .font(SevaTypography.elderlyBody)
                                        .foregroundColor(.white)
                                    Text(med.dosage)
                                        .font(SevaTypography.elderlyCaption)
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                
                                Spacer()
                                
                                if vm.selectedMedications.contains(med.name) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(SevaColors.taken)
                                        .transition(.scale)
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(vm.selectedMedications.contains(med.name) ? SevaColors.taken.opacity(0.1) : Color.white.opacity(0.06))
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Custom medication
                VStack(alignment: .leading, spacing: 10) {
                    Text("Add Other Medications")
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(.white.opacity(0.6))
                    
                    HStack(spacing: 10) {
                        TextField("Medication name", text: $vm.customMedicationName)
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white)
                            .padding(14)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        Button { vm.addCustomMedication() } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(SevaColors.medication)
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                if !vm.selectedMedications.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Selected (\(vm.selectedMedications.count))")
                            .font(SevaTypography.elderlyCaption)
                            .foregroundColor(.white.opacity(0.6))
                        
                        FlowLayout(spacing: 8) {
                            ForEach(Array(vm.selectedMedications), id: \.self) { med in
                                HStack(spacing: 4) {
                                    Text("💊 \(med)")
                                        .font(SevaTypography.elderlyCaption)
                                        .foregroundColor(.white)
                                    Button { vm.toggleMedication(med) } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(SevaColors.medication.opacity(0.2)))
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
                
                // Skip hint
                Text("You can always add or edit medications later")
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }
        }
    }
}

// MARK: - Step 6: Goals
struct GoalsStep: View {
    @Bindable var vm: OnboardingViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                StepHeader(icon: "target", title: "Set Your Goals", subtitle: "We've pre-set goals based on your profile")
                
                VStack(spacing: 20) {
                    // Step Goal
                    GoalCard(
                        icon: "figure.walk",
                        title: "Daily Steps",
                        value: "\(vm.stepTarget)",
                        unit: "steps",
                        color: SevaColors.activity
                    ) {
                        Slider(value: Binding(
                            get: { Double(vm.stepTarget) },
                            set: { vm.stepTarget = Int($0) }
                        ), in: 1000...15000, step: 500)
                        .tint(SevaColors.activity)
                    }
                    
                    // Water Goal
                    GoalCard(
                        icon: "drop.fill",
                        title: "Daily Water",
                        value: String(format: "%.1f", vm.waterTarget / 1000),
                        unit: "liters",
                        color: SevaColors.hydration
                    ) {
                        Slider(value: $vm.waterTarget, in: 500...4000, step: 250)
                            .tint(SevaColors.hydration)
                    }
                    
                    // Calorie Goal
                    GoalCard(
                        icon: "flame.fill",
                        title: "Daily Calories",
                        value: "\(vm.calorieTarget)",
                        unit: "kcal",
                        color: SevaColors.nutrition
                    ) {
                        Slider(value: Binding(
                            get: { Double(vm.calorieTarget) },
                            set: { vm.calorieTarget = Int($0) }
                        ), in: 1000...3000, step: 100)
                        .tint(SevaColors.nutrition)
                    }
                    
                    // Carb Limit
                    GoalCard(
                        icon: "leaf.fill",
                        title: "Carb Limit",
                        value: "\(Int(vm.carbLimit))",
                        unit: "grams",
                        color: SevaColors.carbsSafe
                    ) {
                        Slider(value: $vm.carbLimit, in: 80...250, step: 10)
                            .tint(SevaColors.carbsSafe)
                    }
                }
                .padding(.horizontal, 24)
                
                // Smart suggestion
                Button {
                    withAnimation { vm.suggestGoals() }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "wand.and.stars")
                        Text("Auto-set based on my conditions")
                    }
                    .font(SevaTypography.elderlyCaption)
                    .foregroundColor(SevaColors.coach)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(Capsule().fill(SevaColors.coach.opacity(0.15)))
                }
            }
        }
    }
}

struct GoalCard<Content: View>: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let color: Color
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                
                Text(title)
                    .font(SevaTypography.elderlyBody)
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text(value)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(color)
                    Text(unit)
                        .font(SevaTypography.elderlyCaption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            
            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
}

// MARK: - Step 7: Permissions
struct PermissionsStep: View {
    @Bindable var vm: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            StepHeader(icon: "lock.open.fill", title: "Enable Features", subtitle: "These permissions help us track your health automatically")
            
            VStack(spacing: 16) {
                PermissionCard(
                    icon: "heart.fill",
                    title: "Health Data (HealthKit)",
                    subtitle: "Track steps, workouts, and heart rate automatically",
                    isGranted: vm.healthKitGranted,
                    color: SevaColors.medication
                ) {
                    vm.healthKitGranted = true
                }
                
                PermissionCard(
                    icon: "bell.fill",
                    title: "Notifications",
                    subtitle: "Medicine reminders, water nudges, and exercise prompts",
                    isGranted: vm.notificationsGranted,
                    color: SevaColors.nutrition
                ) {
                    vm.notificationsGranted = true
                }
                
                PermissionCard(
                    icon: "camera.fill",
                    title: "Camera",
                    subtitle: "Snap food photos for instant nutrition analysis",
                    isGranted: vm.cameraGranted,
                    color: SevaColors.activity
                ) {
                    vm.cameraGranted = true
                }
            }
            .padding(.horizontal, 24)
            
            Text("You can change these anytime in Settings")
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.4))
            
            Spacer()
        }
    }
}

struct PermissionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let isGranted: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(SevaTypography.elderlyBody)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(2)
            }
            
            Spacer()
            
            Button(action: action) {
                Text(isGranted ? "Enabled" : "Enable")
                    .font(SevaTypography.elderlyCaption.bold())
                    .foregroundColor(isGranted ? .white : color)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(isGranted ? SevaColors.taken : color.opacity(0.2))
                    )
            }
            .disabled(isGranted)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
        )
    }
}

// MARK: - Step 8: Complete
struct CompleteStep: View {
    @Bindable var vm: OnboardingViewModel
    @State private var showCheckmark = false
    @State private var showText = false
    @State private var showCards = false
    @State private var showButton = false
    
    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            
            // Animated checkmark
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [SevaColors.taken.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 30,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .scaleEffect(showCheckmark ? 1 : 0)
                
                Circle()
                    .fill(SevaColors.taken)
                    .frame(width: 100, height: 100)
                    .overlay {
                        Image(systemName: "checkmark")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .scaleEffect(showCheckmark ? 1 : 0)
                    .shadow(color: SevaColors.taken.opacity(0.5), radius: 20)
            }
            
            VStack(spacing: 12) {
                Text("You're All Set!")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(showText ? 1 : 0)
                
                Text("Welcome, \(vm.name.isEmpty ? "Friend" : vm.name.split(separator: " ").first.map(String.init) ?? vm.name)! 🎉")
                    .font(SevaTypography.elderlyBody)
                    .foregroundColor(.white.opacity(0.7))
                    .opacity(showText ? 1 : 0)
            }
            
            // Summary cards
            VStack(spacing: 12) {
                if !vm.selectedConditions.isEmpty {
                    SummaryChip(icon: "stethoscope", text: "\(vm.selectedConditions.count) conditions tracked")
                }
                if !vm.selectedMedications.isEmpty {
                    SummaryChip(icon: "pill.fill", text: "\(vm.selectedMedications.count) medications added")
                }
                SummaryChip(icon: "figure.walk", text: "\(vm.stepTarget) step goal")
                SummaryChip(icon: "drop.fill", text: "\(String(format: "%.1f", vm.waterTarget / 1000))L water goal")
            }
            .opacity(showCards ? 1 : 0)
            .offset(y: showCards ? 0 : 20)
            
            Spacer()
            
            // Start button
            Button {
                vm.completeOnboarding()
            } label: {
                HStack(spacing: 8) {
                    Text("Start My Health Journey")
                    Image(systemName: "arrow.right")
                }
                .font(SevaTypography.elderlyBody.bold())
                .foregroundColor(.white)
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [SevaColors.taken, SevaColors.activity],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: SevaColors.taken.opacity(0.4), radius: 12)
                .padding(.horizontal, 32)
            }
            .opacity(showButton ? 1 : 0)
            .offset(y: showButton ? 0 : 20)
            .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6).delay(0.2)) { showCheckmark = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.5)) { showText = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.8)) { showCards = true }
            withAnimation(.easeOut(duration: 0.4).delay(1.1)) { showButton = true }
        }
    }
}

struct SummaryChip: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(SevaColors.taken)
            Text(text)
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Capsule().fill(Color.white.opacity(0.08)))
    }
}

// MARK: - Shared Step Header
struct StepHeader: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(SevaColors.medication.opacity(0.15))
                    .frame(width: 64, height: 64)
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(SevaColors.medication)
            }
            
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            
            Text(subtitle)
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
        .padding(.bottom, 8)
    }
}
