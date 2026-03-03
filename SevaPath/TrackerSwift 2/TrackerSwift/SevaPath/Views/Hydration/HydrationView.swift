import SwiftUI

struct HydrationView: View {
    @State private var entries: [HydrationEntry] = []
    @State private var showAddWater = false
    @State private var selectedContainer: ContainerType = .mediumGlass
    @State private var showWaveAnimation = false
    
    let waterTarget: Double = 2000 // ml
    
    var totalWater: Double {
        entries.reduce(0) { $0 + $1.amountML }
    }
    
    var progress: Double {
        min(totalWater / waterTarget, 1.0)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: - Water Progress
                waterProgress
                
                // MARK: - Quick Add Buttons
                quickAddButtons
                
                // MARK: - Hydration Timeline
                hydrationTimeline
                
                // MARK: - Hydration Insights
                hydrationInsights
            }
            .padding()
        }
        .background(SevaColors.background)
        .navigationTitle("Hydration")
    }
    
    // MARK: - Water Progress
    private var waterProgress: some View {
        VStack(spacing: 16) {
            ZStack {
                // Water bottle visual
                WaterBottleView(fillLevel: progress)
                    .frame(width: 140, height: 200)
                
                // Overlay text
                VStack(spacing: 4) {
                    Text("\(Int(totalWater))")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("/ \(Int(waterTarget)) ml")
                        .font(SevaTypography.caregiverBody)
                        .foregroundColor(SevaColors.textSecondary)
                }
            }
            
            // Status text
            HStack(spacing: 8) {
                Image(systemName: progress >= 1.0 ? "checkmark.circle.fill" : "drop.fill")
                    .foregroundColor(progress >= 1.0 ? SevaColors.taken : SevaColors.hydration)
                
                Text(progress >= 1.0 ? "You've reached your water goal!" :
                     "\(Int(waterTarget - totalWater)) ml more to go!")
                    .font(SevaTypography.caregiverBody)
                    .foregroundColor(progress >= 1.0 ? SevaColors.taken : .white)
            }
            
            Text("\(entries.count) glasses today • Last at \(entries.last?.timestamp.formatted(date: .omitted, time: .shortened) ?? "N/A")")
                .font(SevaTypography.caregiverCaption)
                .foregroundColor(SevaColors.textTertiary)
        }
        .sevaCard()
    }
    
    // MARK: - Quick Add Buttons
    private var quickAddButtons: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick Add", icon: "plus.circle")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(ContainerType.allCases, id: \.self) { container in
                    WaterButton(container: container) {
                        withAnimation(SevaAnimations.bouncy) {
                            let entry = HydrationEntry(
                                amountML: container.volumeML,
                                containerType: container
                            )
                            entries.append(entry)
                            showWaveAnimation = true
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Hydration Timeline
    private var hydrationTimeline: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Today's Timeline", icon: "clock")
            
            ForEach(entries.sorted(by: { $0.timestamp < $1.timestamp })) { entry in
                HStack(spacing: 14) {
                    Text(entry.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(SevaColors.textSecondary)
                        .frame(width: 65)
                    
                    Image(systemName: entry.containerType.icon)
                        .font(.system(size: 18))
                        .foregroundColor(SevaColors.hydration)
                    
                    Text("\(Int(entry.amountML)) ml")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("(\(entry.containerType.rawValue))")
                        .font(.system(size: 13))
                        .foregroundColor(SevaColors.textTertiary)
                    
                    Spacer()
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(SevaColors.surfaceElevated)
                )
            }
        }
    }
    
    // MARK: - Hydration Insights
    private var hydrationInsights: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Reminders & Tips", icon: "lightbulb.fill")
            
            if totalWater < waterTarget * 0.5 {
                AlertBanner(
                    message: "You've only had \(Int(totalWater))ml water today. Dehydration increases dizziness risk with your BP medication (Amlodipine).",
                    priority: .urgent,
                    action: "Drink Now",
                    onAction: {
                        withAnimation {
                            entries.append(HydrationEntry(amountML: 250, containerType: .mediumGlass))
                        }
                    }
                )
            }
            
            AlertBanner(
                message: "💡 Tip: Drink 2 glasses of water immediately after waking up. This improves medication absorption and BP stability.",
                priority: .low,
                action: nil,
                onAction: nil
            )
        }
    }
}

// MARK: - Water Button
struct WaterButton: View {
    let container: ContainerType
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: container.icon)
                    .font(.system(size: 24))
                    .foregroundColor(SevaColors.hydration)
                
                Text("\(Int(container.volumeML)) ml")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                
                Text(container.rawValue)
                    .font(.system(size: 10))
                    .foregroundColor(SevaColors.textTertiary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(SevaColors.hydration.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(SevaColors.hydration.opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - Water Bottle Visual
struct WaterBottleView: View {
    let fillLevel: Double // 0.0 to 1.0
    
    @State private var waveOffset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let waterHeight = height * CGFloat(fillLevel)
            
            ZStack {
                // Bottle outline
                RoundedRectangle(cornerRadius: 24)
                    .stroke(SevaColors.hydration.opacity(0.3), lineWidth: 2)
                
                // Water fill
                VStack {
                    Spacer()
                    
                    ZStack {
                        // Wave effect
                        WaveShape(offset: waveOffset, amplitude: 5)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        SevaColors.hydration.opacity(0.6),
                                        SevaColors.hydration.opacity(0.3)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: waterHeight)
                        
                        // Solid water
                        Rectangle()
                            .fill(SevaColors.hydration.opacity(0.2))
                            .frame(height: max(waterHeight - 10, 0))
                            .offset(y: 5)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 22))
            }
            .onAppear {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    waveOffset = width
                }
            }
        }
    }
}

// MARK: - Wave Shape
struct WaveShape: Shape {
    var offset: CGFloat
    var amplitude: CGFloat
    
    var animatableData: CGFloat {
        get { offset }
        set { offset = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: 0, y: amplitude))
        
        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let y = sin((relativeX + offset / width) * .pi * 2) * amplitude + amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
}
