import SwiftUI

// MARK: - SevaPath Color System
struct SevaColors {
    // MARK: Primary Module Colors
    static let medication = Color(hex: "#2E7D32")       // Seva Green
    static let nutrition = Color(hex: "#FF6F00")          // Warm Orange
    static let activity = Color(hex: "#1976D2")           // Energetic Blue
    static let hydration = Color(hex: "#03A9F4")          // Water Blue
    static let records = Color(hex: "#7B1FA2")            // Deep Purple
    static let coach = Color(hex: "#00897B")              // Teal
    static let gamification = Color(hex: "#F9A825")       // Gold
    static let dashboard = Color(hex: "#455A64")          // Blue Grey
    
    // MARK: Semantic Colors
    static let success = Color(hex: "#2E7D32")
    static let warning = Color(hex: "#F57F17")
    static let urgent = Color(hex: "#C62828")
    static let info = Color(hex: "#1565C0")
    static let positive = Color(hex: "#1B5E20")
    
    // MARK: Status Colors
    static let taken = Color(hex: "#4CAF50")
    static let pending = Color(hex: "#FFC107")
    static let missed = Color(hex: "#EF5350")
    static let skipped = Color(hex: "#9E9E9E")
    
    // MARK: Nutrition Traffic Light
    static let carbsSafe = Color(hex: "#4CAF50")
    static let carbsModerate = Color(hex: "#FF9800")
    static let carbsHigh = Color(hex: "#F44336")
    
    // MARK: Background & Surface
    static let background = Color(hex: "#0F1923")
    static let surface = Color(hex: "#1A2733")
    static let surfaceElevated = Color(hex: "#243442")
    static let cardBackground = Color(hex: "#1E2D3D")
    
    // MARK: Text
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "#B0BEC5")
    static let textTertiary = Color(hex: "#78909C")
    
    // MARK: Gradients
    static let medicationGradient = LinearGradient(
        colors: [Color(hex: "#2E7D32"), Color(hex: "#43A047")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let nutritionGradient = LinearGradient(
        colors: [Color(hex: "#FF6F00"), Color(hex: "#FFA726")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let activityGradient = LinearGradient(
        colors: [Color(hex: "#1976D2"), Color(hex: "#42A5F5")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let hydrationGradient = LinearGradient(
        colors: [Color(hex: "#0277BD"), Color(hex: "#03A9F4")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let heroGradient = LinearGradient(
        colors: [Color(hex: "#0F1923"), Color(hex: "#1A2733"), Color(hex: "#0D2137")],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let scoreGradient = LinearGradient(
        colors: [Color(hex: "#43A047"), Color(hex: "#66BB6A"), Color(hex: "#A5D6A7")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let glassEffect = Color.white.opacity(0.08)
}

// MARK: - Color Extension for Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Modifiers
struct SevaCardStyle: ViewModifier {
    var color: Color = SevaColors.cardBackground
    
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

struct SevaGlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
    }
}

extension View {
    func sevaCard(color: Color = SevaColors.cardBackground) -> some View {
        modifier(SevaCardStyle(color: color))
    }
    
    func sevaGlassCard() -> some View {
        modifier(SevaGlassCard())
    }
}
