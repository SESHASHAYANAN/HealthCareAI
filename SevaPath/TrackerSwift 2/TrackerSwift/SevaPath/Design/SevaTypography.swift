import SwiftUI

// MARK: - SevaPath Typography System
struct SevaTypography {
    // MARK: Elderly View (Extra Large - Minimum 24pt)
    static let elderlyHeading = Font.system(size: 32, weight: .bold, design: .rounded)
    static let elderlyBody = Font.system(size: 24, weight: .regular, design: .rounded)
    static let elderlyButton = Font.system(size: 24, weight: .semibold, design: .rounded)
    static let elderlyCaption = Font.system(size: 20, weight: .regular, design: .rounded)
    static let elderlyScore = Font.system(size: 56, weight: .bold, design: .rounded)
    
    // MARK: Caregiver View
    static let caregiverTitle = Font.system(size: 24, weight: .bold, design: .rounded)
    static let caregiverHeading = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let caregiverBody = Font.system(size: 16, weight: .regular)
    static let caregiverCaption = Font.system(size: 14, weight: .regular)
    static let caregiverMetric = Font.system(size: 28, weight: .bold, design: .rounded)
    
    // MARK: Doctor View (Clinical)
    static let clinicalTitle = Font.system(size: 20, weight: .semibold)
    static let clinicalBody = Font.system(size: 14, weight: .regular)
    static let clinicalData = Font.system(size: 14, weight: .medium, design: .monospaced)
    static let clinicalCaption = Font.system(size: 12, weight: .regular)
    
    // MARK: General Purpose (used by MetricSummarySheet, MealOptionPopup, etc.)
    static let headline = Font.system(size: 17, weight: .semibold)
    static let subheadline = Font.system(size: 15, weight: .regular)
    static let body = Font.system(size: 17, weight: .regular)
    static let title3 = Font.system(size: 20, weight: .regular)
    static let caption = Font.system(size: 12, weight: .regular)
    
    // MARK: Shared
    static let tabLabel = Font.system(size: 10, weight: .medium)
    static let badgeLabel = Font.system(size: 12, weight: .bold)
    static let sectionHeader = Font.system(size: 18, weight: .semibold, design: .rounded)
    static let metricValue = Font.system(size: 36, weight: .bold, design: .rounded)
    static let metricUnit = Font.system(size: 14, weight: .medium)
    static let streakNumber = Font.system(size: 48, weight: .heavy, design: .rounded)
}

// MARK: - Elderly Friendly Text Styles
struct ElderlyText: ViewModifier {
    var style: ElderlyTextStyle = .body
    
    enum ElderlyTextStyle {
        case heading, body, button, caption, score
    }
    
    func body(content: Content) -> some View {
        switch style {
        case .heading:
            content
                .font(SevaTypography.elderlyHeading)
                .foregroundColor(SevaColors.textPrimary)
        case .body:
            content
                .font(SevaTypography.elderlyBody)
                .foregroundColor(SevaColors.textPrimary)
        case .button:
            content
                .font(SevaTypography.elderlyButton)
                .foregroundColor(.white)
        case .caption:
            content
                .font(SevaTypography.elderlyCaption)
                .foregroundColor(SevaColors.textSecondary)
        case .score:
            content
                .font(SevaTypography.elderlyScore)
                .foregroundColor(SevaColors.textPrimary)
        }
    }
}

extension View {
    func elderlyText(_ style: ElderlyText.ElderlyTextStyle = .body) -> some View {
        modifier(ElderlyText(style: style))
    }
}
