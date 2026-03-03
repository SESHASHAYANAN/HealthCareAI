import SwiftUI

struct NutritionView: View {
    @State private var foodEntries: [FoodEntry] = []
    @State private var showFoodCamera = false
    @State private var showManualEntry = false
    @State private var showMealSwaps = false
    @State private var showModelDownload = false
    @State private var selectedMealType: MealType = .lunch
    @State private var isLoadingSwaps = false
    @State private var mealSwaps: [AIService.MealSwap] = []
    @State private var modelManager = LLMModelManager.shared
    
    // Daily totals
    var totalCalories: Double { foodEntries.reduce(0) { $0 + $1.totalCalories } }
    var totalCarbs: Double { foodEntries.reduce(0) { $0 + $1.totalCarbs } }
    var totalProtein: Double { foodEntries.reduce(0) { $0 + $1.totalProtein } }
    var totalFat: Double { foodEntries.reduce(0) { $0 + $1.totalFat } }
    
    let calorieTarget: Double = 1600
    let carbLimit: Double = 150
    let proteinTarget: Double = 60
    let fatLimit: Double = 50
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Macro Overview
                    macroOverview
                    
                    // MARK: - Quick Actions
                    quickActions
                    
                    // MARK: - Meal Timeline
                    mealTimeline
                    
                    // MARK: - AI Insights
                    nutritionInsights
                    
                    // MARK: - Food Database Search
                    foodSearchButton
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("Nutrition")
            .sheet(isPresented: $showFoodCamera) {
                FoodCameraView { name, cal, carbs, protein, fat in
                    let entry = FoodEntry(
                        mealType: selectedMealType,
                        totalCalories: cal,
                        totalCarbs: carbs,
                        totalProtein: protein,
                        totalFat: fat
                    )
                    foodEntries.append(entry)
                }
            }
            .sheet(isPresented: $showManualEntry) {
                ManualFoodEntrySheet()
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showMealSwaps) {
                MealSwapSheet(swaps: mealSwaps)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showModelDownload) {
                AIModelDownloadView()
            }
        }
    }
    
    // MARK: - Macro Overview
    private var macroOverview: some View {
        VStack(spacing: 16) {
            // Calorie ring
            HStack(spacing: 20) {
                HealthScoreRing(
                    score: Int(totalCalories),
                    maxScore: Int(calorieTarget),
                    label: "kcal",
                    color: SevaColors.nutrition,
                    size: 100
                )
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(Int(calorieTarget - totalCalories)) kcal remaining")
                        .font(SevaTypography.caregiverHeading)
                        .foregroundColor(.white)
                    
                    Text("For dinner, try Roti + Paneer")
                        .font(SevaTypography.caregiverCaption)
                        .foregroundColor(SevaColors.textSecondary)
                }
            }
            
            // Macro bars
            HStack(spacing: 12) {
                MacroBar(label: "Carbs", current: totalCarbs, target: carbLimit, color: carbColor, unit: "g")
                MacroBar(label: "Protein", current: totalProtein, target: proteinTarget, color: proteinColor, unit: "g")
                MacroBar(label: "Fat", current: totalFat, target: fatLimit, color: .purple, unit: "g")
            }
        }
        .sevaCard()
    }
    
    var carbColor: Color {
        if totalCarbs > carbLimit * 0.9 { return SevaColors.carbsHigh }
        if totalCarbs > carbLimit * 0.7 { return SevaColors.carbsModerate }
        return SevaColors.carbsSafe
    }
    
    var proteinColor: Color {
        if totalProtein < proteinTarget * 0.6 { return SevaColors.carbsHigh }
        if totalProtein < proteinTarget * 0.8 { return SevaColors.carbsModerate }
        return SevaColors.carbsSafe
    }
    
    // MARK: - Quick Actions
    private var quickActions: some View {
        HStack(spacing: 12) {
            QuickActionButton(
                icon: "camera.fill",
                label: "Snap Meal",
                color: SevaColors.nutrition
            ) {
                if modelManager.isFoodModelReady {
                    showFoodCamera = true
                } else {
                    showModelDownload = true
                }
            }
            
            QuickActionButton(
                icon: "square.and.pencil",
                label: "Manual Log",
                color: SevaColors.coach
            ) {
                showManualEntry = true
            }
            
            QuickActionButton(
                icon: "sparkles",
                label: "AI Swaps",
                color: SevaColors.gamification
            ) {
                guard modelManager.isLlamaReady else { showModelDownload = true; return }
                Task {
                    isLoadingSwaps = true
                    do {
                        mealSwaps = try await AIService.shared.generateMealSwaps(
                            detectedFood: "2 cups white rice, 1 bowl sambar",
                            currentCarbs: totalCarbs,
                            carbLimit: carbLimit,
                            dietType: .vegetarian
                        )
                    } catch {
                        mealSwaps = []
                    }
                    isLoadingSwaps = false
                    showMealSwaps = true
                }
            }
        }
    }
    
    // MARK: - Meal Timeline
    private var mealTimeline: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today's Meals", icon: "clock")
            
            ForEach(foodEntries.sorted(by: { $0.timestamp < $1.timestamp })) { entry in
                MealTimelineRow(entry: entry)
            }
            
            // Next meal suggestion
            HStack(spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(SevaColors.gamification)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Dinner Suggestion")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("2 Rotis + Grilled Paneer 50g + Raita ≈ 420 cal")
                        .font(.system(size: 13))
                        .foregroundColor(SevaColors.textSecondary)
                }
                
                Spacer()
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(SevaColors.gamification.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(SevaColors.gamification.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Nutrition Insights
    private var nutritionInsights: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "AI Insights", icon: "brain.head.profile")
            
            if totalProtein < proteinTarget * 0.8 {
                AlertBanner(
                    message: "Protein intake low (\(Int(totalProtein))g/\(Int(proteinTarget))g). Add 1 egg at breakfast or 100g paneer at dinner.",
                    priority: .medium,
                    action: "Add Egg",
                    onAction: {}
                )
            }
            
            if totalCarbs > carbLimit * 0.9 {
                AlertBanner(
                    message: "Approaching carb limit (\(Int(totalCarbs))g/\(Int(carbLimit))g). For dinner, choose roti over rice.",
                    priority: .high,
                    action: nil,
                    onAction: nil
                )
            }
        }
    }
    
    // MARK: - Food Database Search
    private var foodSearchButton: some View {
        NavigationLink(destination: FoodDatabaseSearchView()) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(SevaColors.nutrition)
                Text("Search Food Database (1,500+ Indian foods)")
                    .font(SevaTypography.caregiverBody)
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(SevaColors.textTertiary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(SevaColors.cardBackground)
            )
        }
    }
}


// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(color.opacity(0.15))
                        .frame(height: 56)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(color)
                }
                
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(SevaColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Meal Timeline Row
struct MealTimelineRow: View {
    let entry: FoodEntry
    
    var body: some View {
        HStack(spacing: 14) {
            // Time + emoji
            VStack(spacing: 4) {
                Text(entry.mealType.emoji)
                    .font(.system(size: 20))
                Text(entry.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(SevaColors.textSecondary)
            }
            .frame(width: 55)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.mealType.rawValue)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    NutritionBadge(value: "\(Int(entry.totalCalories))", unit: "cal", color: SevaColors.nutrition)
                    NutritionBadge(value: "\(Int(entry.totalCarbs))g", unit: "carb", color: entry.totalCarbs > 60 ? SevaColors.carbsHigh : SevaColors.carbsSafe)
                    NutritionBadge(value: "\(Int(entry.totalProtein))g", unit: "pro", color: SevaColors.activity)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(SevaColors.textTertiary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(SevaColors.surfaceElevated)
        )
    }
}

// MARK: - Nutrition Badge
struct NutritionBadge: View {
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 2) {
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
            Text(unit)
                .font(.system(size: 10))
                .foregroundColor(color.opacity(0.7))
        }
    }
}

// MARK: - Manual Food Entry Sheet
struct ManualFoodEntrySheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var selectedMealType: MealType = .lunch
    @State private var searchResults: [NutritionItem] = []
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Meal type picker
                Picker("Meal Type", selection: $selectedMealType) {
                    ForEach(MealType.allCases, id: \.self) { meal in
                        Text("\(meal.emoji) \(meal.rawValue)").tag(meal)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search food (e.g., idli, dosa, rice)", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal)
                .onChange(of: searchText) { _, newValue in
                    if newValue.count >= 2 {
                        searchResults = NutritionDatabase.shared.search(newValue)
                    } else {
                        searchResults = []
                    }
                }
                
                // Results
                List(searchResults) { food in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(food.name)
                                .font(.headline)
                            Spacer()
                            Text("\(Int(food.calories)) cal")
                                .font(.subheadline)
                                .foregroundColor(SevaColors.nutrition)
                        }
                        
                        Text("\(food.nameTamil) • \(food.servingSize)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 16) {
                            Text("C: \(Int(food.carbs))g")
                            Text("P: \(Int(food.protein))g")
                            Text("F: \(Int(food.fat))g")
                            if food.isHighGI {
                                Text("⚠️ High GI")
                                    .foregroundColor(SevaColors.warning)
                            }
                        }
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Log Food")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Meal Swap Sheet
struct MealSwapSheet: View {
    let swaps: [AIService.MealSwap]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text("Smart Swaps for Your Meal")
                        .font(SevaTypography.caregiverTitle)
                        .foregroundColor(.white)
                    
                    ForEach(swaps) { swap in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: "arrow.triangle.swap")
                                    .foregroundColor(SevaColors.nutrition)
                                Text(swap.action)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            
                            Text(swap.nutritionChange)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(SevaColors.taken)
                            
                            Text(swap.benefit)
                                .font(.system(size: 14))
                                .foregroundColor(SevaColors.textSecondary)
                            
                            if let instructions = swap.instructions {
                                HStack(spacing: 6) {
                                    Image(systemName: "book.closed")
                                        .font(.system(size: 12))
                                    Text(instructions)
                                        .font(.system(size: 13))
                                }
                                .foregroundColor(SevaColors.textTertiary)
                            }
                            
                            Button("I'll follow this ✅") {}
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(SevaColors.medication)
                        }
                        .sevaCard()
                    }
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("AI Meal Swaps")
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

// MARK: - Food Database Search View
struct FoodDatabaseSearchView: View {
    @State private var searchText = ""
    @State private var results: [NutritionItem] = []
    @State private var selectedCategory: String? = nil
    
    var categories: [String] { NutritionDatabase.shared.categories }
    
    var body: some View {
        VStack(spacing: 0) {
            // Category chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { cat in
                        Button {
                            selectedCategory = selectedCategory == cat ? nil : cat
                            if let selected = selectedCategory {
                                results = NutritionDatabase.shared.foodsByCategory(selected)
                            } else {
                                results = []
                            }
                        } label: {
                            Text(cat)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(selectedCategory == cat ? .white : SevaColors.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(selectedCategory == cat ? SevaColors.nutrition : SevaColors.surfaceElevated)
                                )
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)
            
            List(results) { food in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(food.name)
                            .font(.headline)
                        Spacer()
                        Text("\(Int(food.calories)) cal")
                            .foregroundColor(SevaColors.nutrition)
                    }
                    
                    Text("\(food.nameTamil) • \(food.nameHindi)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 12) {
                        Text("Carbs: \(Int(food.carbs))g")
                        Text("Protein: \(Int(food.protein))g")
                        Text("Fat: \(Int(food.fat))g")
                        Text("GI: \(food.glycemicIndex)")
                            .foregroundColor(food.isHighGI ? .red : .green)
                    }
                    .font(.caption2)
                    .foregroundColor(.secondary)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search Indian foods...")
        .onChange(of: searchText) { _, newValue in
            if newValue.count >= 2 {
                results = NutritionDatabase.shared.search(newValue)
            } else if selectedCategory == nil {
                results = []
            }
        }
        .navigationTitle("Food Database")
    }
}
