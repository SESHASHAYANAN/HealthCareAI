import SwiftUI

// MARK: - SevaPath Animation System
struct SevaAnimations {
    // MARK: Timing
    static let quick: Double = 0.2
    static let standard: Double = 0.35
    static let slow: Double = 0.6
    static let celebration: Double = 1.0
    
    // MARK: Spring Presets
    static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.6, blendDuration: 0)
    static let smooth = Animation.spring(response: 0.5, dampingFraction: 0.8, blendDuration: 0)
    static let gentle = Animation.spring(response: 0.6, dampingFraction: 0.9, blendDuration: 0)
    
    // MARK: Ease Presets
    static let easeQuick = Animation.easeInOut(duration: quick)
    static let easeStandard = Animation.easeInOut(duration: standard)
    static let easeSlow = Animation.easeOut(duration: slow)
}

// MARK: - Pulse Animation Modifier
struct PulseAnimation: ViewModifier {
    @State private var isPulsing = false
    var color: Color = SevaColors.medication
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Circle()
                    .stroke(color, lineWidth: 2)
                    .scaleEffect(isPulsing ? 1.5 : 1.0)
                    .opacity(isPulsing ? 0 : 0.6)
            )
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    isPulsing = true
                }
            }
    }
}

// MARK: - Shake Animation Modifier
struct ShakeAnimation: ViewModifier {
    @State private var shaking = false
    var trigger: Bool
    
    func body(content: Content) -> some View {
        content
            .offset(x: shaking ? -5 : 0)
            .animation(
                shaking ?
                Animation.easeInOut(duration: 0.08).repeatCount(5, autoreverses: true) :
                    .default,
                value: shaking
            )
            .onChange(of: trigger) { _, newValue in
                if newValue {
                    shaking = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        shaking = false
                    }
                }
            }
    }
}

// MARK: - Confetti Particle View
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var isAnimating = false
    
    let colors: [Color] = [
        SevaColors.medication,
        SevaColors.nutrition,
        SevaColors.activity,
        SevaColors.hydration,
        SevaColors.gamification,
        .pink, .purple, .cyan
    ]
    
    struct ConfettiParticle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var rotation: Double
        var scale: CGFloat
        var color: Color
        var shape: Int // 0 = circle, 1 = rectangle, 2 = triangle
    }
    
    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Group {
                    switch particle.shape {
                    case 0:
                        Circle()
                            .fill(particle.color)
                            .frame(width: 8, height: 8)
                    case 1:
                        Rectangle()
                            .fill(particle.color)
                            .frame(width: 6, height: 10)
                    default:
                        Triangle()
                            .fill(particle.color)
                            .frame(width: 8, height: 8)
                    }
                }
                .position(x: particle.x, y: particle.y)
                .rotationEffect(.degrees(particle.rotation))
                .scaleEffect(particle.scale)
            }
        }
        .onAppear {
            generateParticles()
            withAnimation(.easeOut(duration: SevaAnimations.celebration)) {
                isAnimating = true
            }
        }
    }
    
    private func generateParticles() {
        for _ in 0..<30 {
            particles.append(ConfettiParticle(
                x: CGFloat.random(in: 50...350),
                y: CGFloat.random(in: -50...0),
                rotation: Double.random(in: 0...360),
                scale: CGFloat.random(in: 0.5...1.5),
                color: colors.randomElement() ?? .white,
                shape: Int.random(in: 0...2)
            ))
        }
    }
}

// MARK: - Triangle Shape
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Progress Ring Animation
struct AnimatedProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let gradient: LinearGradient
    let size: CGFloat
    
    @State private var animatedProgress: Double = 0
    
    init(
        progress: Double,
        lineWidth: CGFloat = 12,
        gradient: LinearGradient = SevaColors.scoreGradient,
        size: CGFloat = 120
    ) {
        self.progress = min(max(progress, 0), 1)
        self.lineWidth = lineWidth
        self.gradient = gradient
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: lineWidth)
            
            // Progress ring
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(SevaAnimations.smooth, value: animatedProgress)
        }
        .frame(width: size, height: size)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                animatedProgress = progress
            }
        }
    }
}

// MARK: - View Extensions
extension View {
    func pulseEffect(color: Color = SevaColors.medication) -> some View {
        modifier(PulseAnimation(color: color))
    }
    
    func shakeEffect(trigger: Bool) -> some View {
        modifier(ShakeAnimation(trigger: trigger))
    }
}
