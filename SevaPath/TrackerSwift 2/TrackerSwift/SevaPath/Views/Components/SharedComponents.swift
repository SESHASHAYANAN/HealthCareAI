import SwiftUI

// MARK: - Shared UI Components

// MARK: Health Score Ring
struct HealthScoreRing: View {
    let score: Int
    let maxScore: Int
    let label: String
    let color: Color
    let size: CGFloat
    let lineWidth: CGFloat
    
    @State private var animatedProgress: Double = 0
    
    init(score: Int, maxScore: Int = 100, label: String = "Score", color: Color = SevaColors.medication, size: CGFloat = 120, lineWidth: CGFloat? = nil) {
        self.score = score
        self.maxScore = maxScore
        self.label = label
        self.color = color
        self.size = size
        self.lineWidth = lineWidth ?? (size / 10)
    }
    
    var progress: Double {
        Double(score) / Double(maxScore)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        colors: [color, color.opacity(0.6), color],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 2) {
                Text("\(score)")
                    .font(.system(size: size / 3, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.system(size: size / 10, weight: .medium))
                    .foregroundColor(SevaColors.textSecondary)
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animatedProgress = progress
            }
        }
    }
}

// MARK: Metric Card
struct MetricCard: View {
    let icon: String
    let title: String
    let value: String
    let target: String
    let progress: Double
    let color: Color
    var status: MetricStatus = .normal
    
    enum MetricStatus {
        case good, warning, urgent, normal
        
        var statusIcon: String {
            switch self {
            case .good: return "checkmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .urgent: return "xmark.circle.fill"
            case .normal: return ""
            }
        }
        
        var statusColor: Color {
            switch self {
            case .good: return SevaColors.taken
            case .warning: return SevaColors.pending
            case .urgent: return SevaColors.missed
            case .normal: return SevaColors.textSecondary
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                
                Spacer()
                
                if status != .normal {
                    Image(systemName: status.statusIcon)
                        .font(.system(size: 16))
                        .foregroundColor(status.statusColor)
                }
            }
            
            Text(title)
                .font(SevaTypography.caregiverCaption)
                .foregroundColor(SevaColors.textSecondary)
            
            Text(value)
                .font(SevaTypography.caregiverMetric)
                .foregroundColor(.white)
            
            HStack(spacing: 4) {
                Text("/ \(target)")
                    .font(SevaTypography.caregiverCaption)
                    .foregroundColor(SevaColors.textTertiary)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * min(progress, 1.0), height: 6)
                }
            }
            .frame(height: 6)
        }
        .sevaCard()
    }
}

// MARK: Voice Input Button
struct VoiceInputButton: View {
    let isListening: Bool
    let action: () -> Void
    var size: CGFloat = 80
    var color: Color = SevaColors.medication
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Pulse rings
                if isListening {
                    Circle()
                        .stroke(color.opacity(0.3), lineWidth: 2)
                        .frame(width: size * 1.4, height: size * 1.4)
                        .scaleEffect(pulseScale)
                        .opacity(2 - Double(pulseScale))
                    
                    Circle()
                        .stroke(color.opacity(0.2), lineWidth: 2)
                        .frame(width: size * 1.6, height: size * 1.6)
                        .scaleEffect(pulseScale * 0.8)
                        .opacity(2 - Double(pulseScale))
                }
                
                // Main button
                Circle()
                    .fill(
                        isListening ?
                        LinearGradient(colors: [color, color.opacity(0.7)], startPoint: .top, endPoint: .bottom) :
                        LinearGradient(colors: [color.opacity(0.8), color.opacity(0.5)], startPoint: .top, endPoint: .bottom)
                    )
                    .frame(width: size, height: size)
                    .shadow(color: color.opacity(0.4), radius: isListening ? 20 : 10)
                
                Image(systemName: isListening ? "waveform" : "mic.fill")
                    .font(.system(size: size / 3, weight: .semibold))
                    .foregroundColor(.white)
                    .symbolEffect(.variableColor, isActive: isListening)
            }
        }
        .accessibilityLabel(isListening ? "Stop listening" : "Start voice input")
        .onAppear {
            if isListening {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    pulseScale = 1.3
                }
            }
        }
        .onChange(of: isListening) { _, newValue in
            if newValue {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    pulseScale = 1.3
                }
            } else {
                pulseScale = 1.0
            }
        }
    }
}

// MARK: Alert Banner
struct AlertBanner: View {
    let message: String
    let priority: InsightPriority
    let action: String?
    let onAction: (() -> Void)?
    
    var backgroundColor: Color {
        switch priority {
        case .urgent: return SevaColors.urgent.opacity(0.15)
        case .high: return SevaColors.warning.opacity(0.15)
        case .medium: return SevaColors.pending.opacity(0.15)
        case .low: return SevaColors.info.opacity(0.15)
        }
    }
    
    var borderColor: Color {
        switch priority {
        case .urgent: return SevaColors.urgent
        case .high: return SevaColors.warning
        case .medium: return SevaColors.pending
        case .low: return SevaColors.info
        }
    }
    
    var icon: String {
        switch priority {
        case .urgent: return "exclamationmark.octagon.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .medium: return "info.circle.fill"
        case .low: return "lightbulb.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(borderColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(message)
                    .font(SevaTypography.caregiverBody)
                    .foregroundColor(.white)
                    .lineLimit(3)
            }
            
            Spacer()
            
            if let action = action, let onAction = onAction {
                Button(action: onAction) {
                    Text(action)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(borderColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(borderColor.opacity(0.2))
                        .cornerRadius(8)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: Animated Badge
struct AnimatedBadge: View {
    let achievement: Achievement
    let showAnimation: Bool
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = -30
    
    var tierColor: Color {
        switch achievement.tier {
        case .bronze: return Color(hex: "#CD7F32")
        case .silver: return Color(hex: "#C0C0C0")
        case .gold: return Color(hex: "#FFD700")
        case .diamond: return Color(hex: "#B9F2FF")
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Glow
                Circle()
                    .fill(tierColor.opacity(achievement.isUnlocked ? 0.2 : 0.05))
                    .frame(width: 80, height: 80)
                
                // Badge circle
                Circle()
                    .fill(achievement.isUnlocked ?
                        LinearGradient(colors: [tierColor, tierColor.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                        LinearGradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 64, height: 64)
                    .overlay(
                        Circle()
                            .stroke(tierColor.opacity(achievement.isUnlocked ? 0.6 : 0.2), lineWidth: 2)
                    )
                
                // Icon
                Image(systemName: achievement.iconName)
                    .font(.system(size: 24))
                    .foregroundColor(achievement.isUnlocked ? .white : .gray)
                
                // Tier emoji
                if achievement.isUnlocked {
                    Text(achievement.tier.emoji)
                        .font(.system(size: 16))
                        .offset(x: 24, y: -24)
                }
            }
            .scaleEffect(showAnimation ? scale : 1.0)
            .opacity(showAnimation ? opacity : 1.0)
            .rotationEffect(.degrees(showAnimation ? rotation : 0))
            
            Text(achievement.title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(achievement.isUnlocked ? .white : SevaColors.textTertiary)
                .lineLimit(1)
            
            if !achievement.isUnlocked {
                ProgressView(value: achievement.progress)
                    .tint(tierColor)
                    .frame(width: 60)
            }
        }
        .frame(width: 90)
        .onAppear {
            if showAnimation {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) {
                    scale = 1.0
                    opacity = 1.0
                    rotation = 0
                }
            }
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    var icon: String? = nil
    var action: (() -> Void)? = nil
    var actionLabel: String = "See All"
    
    var body: some View {
        HStack {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(SevaColors.textSecondary)
            }
            Text(title)
                .font(SevaTypography.sectionHeader)
                .foregroundColor(.white)
            
            Spacer()
            
            if let action = action {
                Button(action: action) {
                    Text(actionLabel)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(SevaColors.activity)
                }
            }
        }
    }
}
