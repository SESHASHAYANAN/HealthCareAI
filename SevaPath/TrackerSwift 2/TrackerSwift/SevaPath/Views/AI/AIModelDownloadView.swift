import SwiftUI

// MARK: - AI Model Download View
// User-facing download experience for Llama 3.2 1B + Food Classifier
// Shows consent, progress, and celebration. No API key required.

struct AIModelDownloadView: View {
    @State private var modelManager = LLMModelManager.shared
    @State private var showDownloadStarted = false
    @State private var showCelebration = false
    @State private var pulseAnimation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                SevaColors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        switch modelManager.llamaState {
                        case .notDownloaded, .checking:
                            consentView
                        case .downloading(let progress):
                            downloadingView(progress: progress)
                        case .extracting:
                            extractingView
                        case .ready:
                            readyView
                        case .error(let message):
                            errorView(message: message)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("AI Engine")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
        }
    }
    
    // MARK: - Consent View
    var consentView: some View {
        VStack(spacing: 24) {
            // AI Brain graphic
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [SevaColors.coach.opacity(0.3), SevaColors.coach.opacity(0.05)],
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [SevaColors.coach, SevaColors.gamification],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    pulseAnimation = true
                }
            }
            
            VStack(spacing: 8) {
                Text("Enable AI Health Coach")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Powered by Llama 3.2 — Runs 100% Offline")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            // Features
            VStack(alignment: .leading, spacing: 14) {
                AIFeatureRow(icon: "brain", title: "Smart Health Coaching", description: "Personalized advice based on your conditions")
                AIFeatureRow(icon: "camera.fill", title: "Food Recognition", description: "Snap a photo → instant calorie estimation")
                AIFeatureRow(icon: "list.clipboard.fill", title: "Care Plan Generation", description: "Daily meal, exercise & medication plans")
                AIFeatureRow(icon: "text.bubble.fill", title: "Medical Q&A", description: "Ask about your medications anytime")
                AIFeatureRow(icon: "chart.bar.fill", title: "Weekly Reports", description: "AI-analyzed health trends & insights")
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            
            // Privacy info
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .foregroundColor(SevaColors.taken)
                    Text("100% Private & Offline")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(SevaColors.taken)
                }
                
                Text("The AI model runs entirely on your iPhone. No data leaves your device. No internet needed after download.")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            .padding(14)
            .background(SevaColors.taken.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            // Download info
            VStack(spacing: 8) {
                HStack {
                    Label("Download Size", systemImage: "arrow.down.circle")
                    Spacer()
                    Text("~625 MB")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white.opacity(0.6))
                
                HStack {
                    Label("Available Space", systemImage: "internaldrive")
                    Spacer()
                    Text("\(modelManager.availableDiskSpaceMB) MB")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(modelManager.hasEnoughDiskSpace ? SevaColors.taken : SevaColors.missed)
                }
                .foregroundColor(.white.opacity(0.6))
                
                HStack {
                    Label("License", systemImage: "doc.text")
                    Spacer()
                    Text("Apache 2.0 (Meta AI)")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundColor(.white.opacity(0.6))
            }
            .font(.system(size: 14))
            .padding(14)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            // Download button
            Button {
                Task {
                    await modelManager.downloadAllModels()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.to.line.compact")
                    Text("Download AI Model")
                }
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: modelManager.hasEnoughDiskSpace ?
                            [SevaColors.coach, SevaColors.gamification] :
                            [Color.gray, Color.gray.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(!modelManager.hasEnoughDiskSpace)
            
            if !modelManager.hasEnoughDiskSpace {
                Text("⚠️ Not enough storage. Free up \(700 - modelManager.availableDiskSpaceMB)MB to continue.")
                    .font(.system(size: 13))
                    .foregroundColor(SevaColors.missed)
                    .multilineTextAlignment(.center)
            }
            
            // Skip button
            Text("You can use basic features without AI")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.3))
        }
    }
    
    // MARK: - Downloading View
    func downloadingView(progress: Double) -> some View {
        VStack(spacing: 24) {
            Spacer(minLength: 40)
            
            // Progress ring
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 8)
                    .frame(width: 160, height: 160)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            colors: [SevaColors.coach, SevaColors.gamification],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: progress)
                
                VStack(spacing: 4) {
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                    Text("\(Int(modelManager.downloadedMB)) / \(Int(modelManager.totalMB)) MB")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            
            VStack(spacing: 8) {
                Text("Downloading AI Model...")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                
                if !modelManager.downloadSpeed.isEmpty {
                    Text(modelManager.downloadSpeed)
                        .font(.system(size: 14))
                        .foregroundColor(SevaColors.coach)
                }
                
                Text("This only happens once. After this, AI works offline forever.")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
            }
            
            // Which model
            VStack(spacing: 8) {
                DownloadItemRow(
                    name: "Llama 3.2 1B Instruct",
                    size: "600 MB",
                    state: modelManager.llamaState
                )
                DownloadItemRow(
                    name: "Food Classifier",
                    size: "25 MB",
                    state: modelManager.foodModelState
                )
            }
            .padding(14)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            Spacer()
        }
    }
    
    // MARK: - Extracting View
    var extractingView: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 60)
            
            ProgressView()
                .scaleEffect(2)
                .tint(SevaColors.coach)
            
            Text("Setting up AI Engine...")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Text("Preparing model for on-device inference")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.4))
            
            Spacer()
        }
    }
    
    // MARK: - Ready View
    var readyView: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 40)
            
            ZStack {
                Circle()
                    .fill(SevaColors.taken.opacity(0.15))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(SevaColors.taken)
            }
            
            VStack(spacing: 8) {
                Text("AI Ready! 🎉")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Your health AI runs 100% offline now")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            VStack(alignment: .leading, spacing: 12) {
                ReadyFeatureCheck(text: "Smart health coaching — active")
                ReadyFeatureCheck(text: "Food recognition — active")
                ReadyFeatureCheck(text: "Care plan generation — active")
                ReadyFeatureCheck(text: "Medical Q&A — active")
                ReadyFeatureCheck(text: "Weekly AI reports — active")
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            // Storage info
            HStack {
                Image(systemName: "internaldrive")
                    .foregroundColor(.white.opacity(0.3))
                Text("Using \(modelManager.totalModelSizeMB) MB on device")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.3))
                Spacer()
                Button("Delete Models") {
                    modelManager.deleteAllModels()
                }
                .font(.system(size: 13))
                .foregroundColor(SevaColors.missed.opacity(0.5))
            }
            
            Spacer()
        }
    }
    
    // MARK: - Error View
    func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Spacer(minLength: 60)
            
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(SevaColors.missed)
            
            Text("Download Failed")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
            
            Button {
                Task {
                    await modelManager.downloadAllModels()
                }
            } label: {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Retry Download")
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(SevaColors.coach)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            
            Spacer()
        }
    }
}

// MARK: - Supporting Views
struct AIFeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(SevaColors.coach)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(description)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
        }
    }
}

struct DownloadItemRow: View {
    let name: String
    let size: String
    let state: LLMModelManager.ModelState
    
    var body: some View {
        HStack(spacing: 10) {
            Group {
                switch state {
                case .ready:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(SevaColors.taken)
                case .downloading:
                    ProgressView()
                        .scaleEffect(0.8)
                case .error:
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(SevaColors.missed)
                default:
                    Image(systemName: "circle")
                        .foregroundColor(.white.opacity(0.2))
                }
            }
            .frame(width: 20)
            
            Text(name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(size)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.4))
        }
    }
}

struct ReadyFeatureCheck: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(SevaColors.taken)
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}
