import SwiftUI

struct GamificationView: View {
    @State private var achievements: [Achievement] = Achievement.allAchievements()
    @State private var totalPoints: Int = 2450
    @State private var weeklyPoints: Int = 380
    @State private var currentLevel: Int = 12
    @State private var showConfetti = false
    @State private var selectedCategory: AchievementType? = nil
    
    let leaderboard: [(name: String, points: Int, avatar: String)] = [
        ("Lakshmi Devi", 2450, "🧓"),
        ("Kamala Aunty", 2380, "👵"),
        ("Savitri Mami", 2210, "👵"),
        ("Sundari Paati", 1980, "👵"),
        ("Radha Amma", 1850, "👵")
    ]
    
    var filteredAchievements: [Achievement] {
        if let cat = selectedCategory {
            return achievements.filter { $0.type == cat }
        }
        return achievements
    }
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: - Points Header
                pointsHeader
                
                // MARK: - Achievement Categories
                achievementCategories
                
                // MARK: - Achievement Grid
                achievementGrid
                
                // MARK: - Leaderboard
                leaderboardSection
                
                // MARK: - Streaks
                streaksSection
            }
            .padding()
        }
        .background(SevaColors.background)
        .navigationTitle("Achievements")
        .overlay {
            if showConfetti {
                ConfettiView()
                    .allowsHitTesting(false)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showConfetti = false
                        }
                    }
            }
        }
    }
    
    // MARK: - Points Header
    private var pointsHeader: some View {
        VStack(spacing: 16) {
            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("⭐")
                        .font(.system(size: 32))
                    Text("\(totalPoints)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(SevaColors.gamification)
                    Text("Total Points")
                        .font(SevaTypography.caregiverCaption)
                        .foregroundColor(SevaColors.textSecondary)
                }
                
                VStack(spacing: 12) {
                    HStack {
                        Text("Level \(currentLevel)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("• Health Champion")
                            .font(SevaTypography.caregiverCaption)
                            .foregroundColor(SevaColors.gamification)
                    }
                    
                    // XP bar
                    VStack(alignment: .leading, spacing: 4) {
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 8)
                                
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(SevaColors.gamification)
                                    .frame(width: geometry.size.width * 0.72, height: 8)
                            }
                        }
                        .frame(height: 8)
                        
                        Text("720 / 1,000 XP to Level \(currentLevel + 1)")
                            .font(.system(size: 11))
                            .foregroundColor(SevaColors.textTertiary)
                    }
                    
                    HStack {
                        Text("This week: +\(weeklyPoints) pts")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(SevaColors.taken)
                        Spacer()
                        Text("\(unlockedCount)/\(achievements.count) badges")
                            .font(.system(size: 13))
                            .foregroundColor(SevaColors.textSecondary)
                    }
                }
            }
        }
        .sevaCard()
    }
    
    // MARK: - Achievement Categories
    private var achievementCategories: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(label: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                
                ForEach(AchievementType.allCases, id: \.self) { type in
                    CategoryChip(
                        label: type.rawValue,
                        icon: type.icon,
                        isSelected: selectedCategory == type
                    ) {
                        selectedCategory = selectedCategory == type ? nil : type
                    }
                }
            }
        }
    }
    
    // MARK: - Achievement Grid
    private var achievementGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Badges", icon: "star.fill")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(filteredAchievements) { achievement in
                    AnimatedBadge(
                        achievement: achievement,
                        showAnimation: false
                    )
                }
            }
        }
    }
    
    // MARK: - Leaderboard
    private var leaderboardSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "🏆 Family Leaderboard", icon: "trophy.fill")
            
            ForEach(Array(leaderboard.enumerated()), id: \.offset) { index, person in
                HStack(spacing: 14) {
                    // Rank
                    ZStack {
                        Circle()
                            .fill(index == 0 ? SevaColors.gamification : Color.white.opacity(0.1))
                            .frame(width: 34, height: 34)
                        
                        Text("\(index + 1)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(index == 0 ? .black : .white)
                    }
                    
                    // Avatar
                    Text(person.avatar)
                        .font(.system(size: 28))
                    
                    // Name
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(person.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                            
                            if index == 0 {
                                Text("👑")
                            }
                        }
                        
                        Text("\(person.points) points")
                            .font(.system(size: 13))
                            .foregroundColor(SevaColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    if index == 0 {
                        Text("YOU")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(SevaColors.gamification)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(SevaColors.gamification.opacity(0.15))
                            .cornerRadius(8)
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(index == 0 ? SevaColors.gamification.opacity(0.08) : SevaColors.surfaceElevated)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(index == 0 ? SevaColors.gamification.opacity(0.2) : .clear, lineWidth: 1)
                        )
                )
            }
        }
    }
    
    // MARK: - Streaks
    private var streaksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "🔥 Active Streaks", icon: "flame.fill")
            
            HStack(spacing: 12) {
                StreakCard(emoji: "💊", label: "Medication", days: 12, color: SevaColors.medication)
                StreakCard(emoji: "🚶", label: "Walking", days: 5, color: SevaColors.activity)
                StreakCard(emoji: "💧", label: "Water", days: 3, color: SevaColors.hydration)
            }
        }
    }
}

// MARK: - Streak Card
struct StreakCard: View {
    let emoji: String
    let label: String
    let days: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(emoji)
                .font(.system(size: 28))
            
            Text("\(days)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            Text("days")
                .font(.system(size: 12))
                .foregroundColor(SevaColors.textSecondary)
            
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(SevaColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.15), lineWidth: 1)
                )
        )
    }
}
