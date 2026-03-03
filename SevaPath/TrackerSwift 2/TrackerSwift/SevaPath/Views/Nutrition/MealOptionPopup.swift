import SwiftUI

// MARK: - Meal Option Popup
// Shows when user taps Breakfast/Lunch/Dinner
// Two options: Default (pre-filled Indian meals) and Custom (voice/text)
// After selection, logs meal and gets Grok healthy chef feedback

struct MealOptionPopup: View {
    let mealType: MealType
    @Binding var isPresented: Bool
    var onMealLogged: ((String) -> Void)?
    
    @State private var showCustomInput = false
    @State private var customMealText = ""
    @State private var selectedDefaultMeal: String? = nil
    @State private var chefFeedback: String = ""
    @State private var isLoadingFeedback = false
    @State private var mealLogged = false
    
    private let l10n = LocalizationManager.shared
    
    enum MealType: String, CaseIterable {
        case breakfast = "Breakfast"
        case lunch = "Lunch"
        case dinner = "Dinner"
        case snack = "Snack"
        
        var icon: String {
            switch self {
            case .breakfast: return "sun.horizon.fill"
            case .lunch: return "sun.max.fill"
            case .dinner: return "moon.stars.fill"
            case .snack: return "leaf.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .breakfast: return .orange
            case .lunch: return .yellow
            case .dinner: return .indigo
            case .snack: return .green
            }
        }
        
        var defaultMeals: [DefaultMeal] {
            switch self {
            case .breakfast:
                return [
                    DefaultMeal(name: "Idli with Sambar", icon: "🥣", calories: 220, carbs: 38),
                    DefaultMeal(name: "Dosa with Chutney", icon: "🥞", calories: 250, carbs: 42),
                    DefaultMeal(name: "Upma", icon: "🍚", calories: 180, carbs: 30),
                    DefaultMeal(name: "Pongal", icon: "🍲", calories: 240, carbs: 36),
                    DefaultMeal(name: "Poha", icon: "🥗", calories: 200, carbs: 34),
                    DefaultMeal(name: "Roti with Sabzi", icon: "🫓", calories: 220, carbs: 32),
                ]
            case .lunch:
                return [
                    DefaultMeal(name: "Rice, Sambar & Vegetables", icon: "🍛", calories: 450, carbs: 65),
                    DefaultMeal(name: "Chapati with Dal", icon: "🫓", calories: 380, carbs: 52),
                    DefaultMeal(name: "Curd Rice", icon: "🍚", calories: 320, carbs: 48),
                    DefaultMeal(name: "Bisibele Bath", icon: "🍲", calories: 400, carbs: 58),
                    DefaultMeal(name: "Lemon Rice", icon: "🍋", calories: 350, carbs: 55),
                    DefaultMeal(name: "Roti with Paneer Curry", icon: "🧀", calories: 420, carbs: 45),
                ]
            case .dinner:
                return [
                    DefaultMeal(name: "Chapati with Sabzi", icon: "🫓", calories: 320, carbs: 42),
                    DefaultMeal(name: "Dosa with Sambar", icon: "🥞", calories: 280, carbs: 40),
                    DefaultMeal(name: "Idli (2) with Chutney", icon: "🥣", calories: 200, carbs: 34),
                    DefaultMeal(name: "Khichdi", icon: "🍲", calories: 260, carbs: 38),
                    DefaultMeal(name: "Rice & Rasam", icon: "🍚", calories: 300, carbs: 50),
                    DefaultMeal(name: "Ragi Mudde with Sambar", icon: "🟤", calories: 280, carbs: 45),
                ]
            case .snack:
                return [
                    DefaultMeal(name: "Fruit Plate", icon: "🍎", calories: 120, carbs: 28),
                    DefaultMeal(name: "Sundal (Chickpeas)", icon: "🫘", calories: 150, carbs: 22),
                    DefaultMeal(name: "Buttermilk", icon: "🥛", calories: 60, carbs: 8),
                    DefaultMeal(name: "Dry Fruits Mix", icon: "🥜", calories: 180, carbs: 15),
                    DefaultMeal(name: "Murukku (2 pcs)", icon: "🍪", calories: 140, carbs: 20),
                    DefaultMeal(name: "Tea with Biscuits", icon: "☕", calories: 100, carbs: 18),
                ]
            }
        }
    }
    
    struct DefaultMeal {
        let name: String
        let icon: String
        let calories: Int
        let carbs: Int
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerSection
                    
                    if mealLogged {
                        mealLoggedSection
                    } else if showCustomInput {
                        customInputSection
                    } else {
                        optionSelector
                    }
                }
                .padding()
            }
            .navigationTitle(localizedMealType)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.localized("cancel")) {
                        isPresented = false
                    }
                }
            }
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack(spacing: 12) {
            Image(systemName: mealType.icon)
                .font(.system(size: 36))
                .foregroundStyle(mealType.color)
            
            VStack(alignment: .leading) {
                Text(l10n.localized("log_meal"))
                    .font(SevaTypography.headline)
                Text(localizedMealType)
                    .font(SevaTypography.title3)
                    .fontWeight(.bold)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(mealType.color.opacity(0.1))
        )
    }
    
    // MARK: - Option Selector
    private var optionSelector: some View {
        VStack(spacing: 16) {
            // Default meals section
            VStack(alignment: .leading, spacing: 12) {
                Label {
                    Text(l10n.localized("default_meal"))
                        .font(SevaTypography.headline)
                        .fontWeight(.semibold)
                } icon: {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                }
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(mealType.defaultMeals, id: \.name) { meal in
                        defaultMealCard(meal)
                    }
                }
            }
            
            Divider()
                .padding(.vertical, 4)
            
            // Custom entry button
            Button {
                withAnimation(.spring(response: 0.3)) {
                    showCustomInput = true
                }
            } label: {
                Label {
                    VStack(alignment: .leading) {
                        Text(l10n.localized("custom_meal"))
                            .font(SevaTypography.headline)
                            .fontWeight(.semibold)
                        Text("Speak or type what you ate")
                            .font(SevaTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "mic.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.blue.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Default Meal Card
    private func defaultMealCard(_ meal: DefaultMeal) -> some View {
        Button {
            logMeal(meal.name)
        } label: {
            VStack(spacing: 8) {
                Text(meal.icon)
                    .font(.system(size: 32))
                
                Text(meal.name)
                    .font(SevaTypography.caption)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                Text("\(meal.calories) cal")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.gray.opacity(0.15))
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Custom Input
    private var customInputSection: some View {
        VStack(spacing: 16) {
            TextField("What did you eat?", text: $customMealText)
                .font(SevaTypography.body)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.15))
                )
            
            HStack(spacing: 12) {
                Button {
                    withAnimation { showCustomInput = false }
                } label: {
                    Text("Back")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.1))
                        )
                }
                .buttonStyle(.plain)
                
                Button {
                    guard !customMealText.isEmpty else { return }
                    logMeal(customMealText)
                } label: {
                    Text(l10n.localized("save"))
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(mealType.color)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Meal Logged Confirmation
    private var mealLoggedSection: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: mealLogged)
            
            Text("Meal Logged! ✅")
                .font(SevaTypography.title3)
                .fontWeight(.bold)
            
            if let meal = selectedDefaultMeal {
                Text(meal)
                    .font(SevaTypography.body)
                    .foregroundStyle(.secondary)
            }
            
            // Chef feedback
            VStack(alignment: .leading, spacing: 8) {
                Label {
                    Text(l10n.localized("meal_feedback"))
                        .font(SevaTypography.headline)
                        .fontWeight(.semibold)
                } icon: {
                    Image(systemName: "frying.pan.fill")
                        .foregroundStyle(.orange)
                }
                
                if isLoadingFeedback {
                    HStack {
                        ProgressView()
                        Text(l10n.localized("ai_thinking"))
                            .font(SevaTypography.body)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text(chefFeedback)
                        .font(SevaTypography.body)
                        .foregroundStyle(.primary)
                        .lineSpacing(4)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.orange.opacity(0.1))
                        )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Button {
                isPresented = false
            } label: {
                Text(l10n.localized("done"))
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(mealType.color)
                    )
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Helpers
    private var localizedMealType: String {
        l10n.localized(mealType.rawValue.lowercased())
    }
    
    private func logMeal(_ meal: String) {
        selectedDefaultMeal = meal
        mealLogged = true
        onMealLogged?(meal)
        
        // Get Grok healthy chef feedback
        isLoadingFeedback = true
        Task {
            do {
                chefFeedback = try await AIService.shared.generateMealFeedback(
                    meal: meal,
                    mealType: mealType.rawValue
                )
            } catch {
                chefFeedback = defaultFeedback(for: meal)
            }
            isLoadingFeedback = false
        }
    }
    
    private func defaultFeedback(for meal: String) -> String {
        "Great choice! Try adding a side of vegetables next time for extra nutrition. 🥗"
    }
}
