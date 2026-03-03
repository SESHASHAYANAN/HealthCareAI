import Foundation
#if canImport(Speech)
import Speech
#endif
#if canImport(AVFoundation)
import AVFoundation
#endif

// MARK: - Voice Service
// Wraps Speech Recognition for Tamil/Hindi/English
// On-device: Uses SFSpeechRecognizer with locale

@Observable
class VoiceService: @unchecked Sendable {
    static let shared = VoiceService()
    
    var isListening = false
    var transcribedText = ""
    var recognizedIntent: VoiceIntent?
    var errorMessage: String?
    var isAuthorized = false
    
    #if canImport(Speech)
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    #endif
    
    #if canImport(AVFoundation)
    private let synthesizer = AVSpeechSynthesizer()
    #endif
    
    enum VoiceIntent {
        case logMedication(medicineName: String?)
        case logFood
        case logWater(amount: String?)
        case startExercise
        case checkStatus
        case askQuestion(question: String)
        case unknown
    }
    
    // MARK: - Authorization
    func requestAuthorization() async -> Bool {
        #if canImport(Speech)
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        let granted = status == .authorized
        await MainActor.run { isAuthorized = granted }
        return granted
        #else
        await MainActor.run { isAuthorized = true }
        return true
        #endif
    }
    
    // MARK: - Start Listening
    func startListening(language: AppLanguage = .english) {
        #if canImport(Speech)
        guard !isListening else { return }
        
        // Cancel any existing task
        recognitionTask?.cancel()
        recognitionTask = nil
        
        let locale = Locale(identifier: language.locale)
        speechRecognizer = SFSpeechRecognizer(locale: locale)
        
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "Speech recognition is not available for this language."
            return
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = true // Privacy: on-device only
        
        do {
            #if os(iOS)
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            #endif
            
            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                recognitionRequest.append(buffer)
            }
            
            audioEngine.prepare()
            try audioEngine.start()
            
            isListening = true
            transcribedText = ""
            errorMessage = nil
            
            recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
                guard let self = self else { return }
                
                if let result = result {
                    let transcription = result.bestTranscription.formattedString
                    let isFinal = result.isFinal
                    DispatchQueue.main.async {
                        self.transcribedText = transcription
                    }
                    
                    if isFinal {
                        DispatchQueue.main.async {
                            self.recognizedIntent = self.processVoiceInput(self.transcribedText)
                            self.stopListening()
                        }
                    }
                }
                
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                        self.stopListening()
                    }
                }
            }
        } catch {
            errorMessage = "Audio engine failed to start: \(error.localizedDescription)"
            isListening = false
        }
        #else
        // Fallback for platforms without Speech
        isListening = true
        errorMessage = "Speech recognition requires an iOS device."
        #endif
    }
    
    // MARK: - Stop Listening
    func stopListening() {
        #if canImport(Speech)
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        #endif
        isListening = false
    }
    
    // MARK: - Intent Recognition (NaturalLanguage-based)
    func processVoiceInput(_ text: String) -> VoiceIntent {
        let lowered = text.lowercased()
        
        // Medication intents
        let medKeywords = ["medicine", "pill", "tablet", "மாத்திரை", "மருந்து", "took", "taken", "சாப்பிட்டேன்", "दवा", "गोली"]
        if medKeywords.contains(where: { lowered.contains($0) }) {
            let medName = extractMedicineName(from: lowered)
            return .logMedication(medicineName: medName)
        }
        
        // Food intents
        let foodKeywords = ["ate", "eat", "food", "meal", "சாப்பிட்டேன்", "சாப்பாடு", "खाना", "खाया"]
        if foodKeywords.contains(where: { lowered.contains($0) }) {
            return .logFood
        }
        
        // Water intents
        let waterKeywords = ["water", "drink", "drank", "தண்ணீர்", "குடித்தேன்", "पानी", "पीया"]
        if waterKeywords.contains(where: { lowered.contains($0) }) {
            let amount = extractWaterAmount(from: lowered)
            return .logWater(amount: amount)
        }
        
        // Exercise intents
        let exerciseKeywords = ["exercise", "walk", "workout", "உடற்பயிற்சி", "நடை", "व्यायाम", "चलना"]
        if exerciseKeywords.contains(where: { lowered.contains($0) }) {
            return .startExercise
        }
        
        // Status intents
        let statusKeywords = ["how am i", "status", "score", "எப்படி", "कैसा"]
        if statusKeywords.contains(where: { lowered.contains($0) }) {
            return .checkStatus
        }
        
        // Question intents
        let questionKeywords = ["what", "why", "how", "when", "can i", "என்ன", "எதற்கு", "क्या", "क्यों"]
        if questionKeywords.contains(where: { lowered.contains($0) }) {
            return .askQuestion(question: text)
        }
        
        return .unknown
    }
    
    // MARK: - Entity Extraction
    private func extractMedicineName(from text: String) -> String? {
        let medicines = ["metformin", "amlodipine", "atorvastatin", "vitamin d", "calcium",
                         "sugar medicine", "bp medicine", "cholesterol medicine",
                         "சர்க்கரை மாத்திரை", "அழுத்த மாத்திரை"]
        
        let mapping: [String: String] = [
            "sugar medicine": "Metformin",
            "sugar": "Metformin",
            "சர்க்கரை": "Metformin",
            "bp medicine": "Amlodipine",
            "bp": "Amlodipine",
            "blood pressure": "Amlodipine",
            "அழுத்த": "Amlodipine",
            "cholesterol": "Atorvastatin",
            "vitamin d": "Vitamin D3",
            "calcium": "Calcium"
        ]
        
        for (key, value) in mapping {
            if text.contains(key) {
                return value
            }
        }
        
        for med in medicines {
            if text.contains(med) {
                return med.capitalized
            }
        }
        
        return nil
    }
    
    private func extractWaterAmount(from text: String) -> String? {
        if text.contains("small") { return "150" }
        if text.contains("medium") || text.contains("glass") { return "250" }
        if text.contains("large") || text.contains("big") { return "350" }
        if text.contains("bottle") { return "500" }
        return nil
    }
    
    // MARK: - Text-to-Speech Response
    func speak(_ text: String, language: AppLanguage? = nil) {
        let locale = language?.locale ?? LocalizationManager.shared.ttsLocale
        #if canImport(AVFoundation)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: locale)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85 // Slightly slower for elderly
        utterance.pitchMultiplier = 1.0
        utterance.volume = 0.9
        synthesizer.speak(utterance)
        #else
        print("🔊 [\(locale)]: \(text)")
        #endif
    }
    
    // MARK: - Stop Speaking
    func stopSpeaking() {
        #if canImport(AVFoundation)
        synthesizer.stopSpeaking(at: .immediate)
        #endif
    }
    
    // MARK: - Simulated Voice Input (for Demo / Testing)
    func simulateVoiceInput(_ text: String) {
        isListening = true
        transcribedText = text
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.recognizedIntent = self?.processVoiceInput(text)
            self?.isListening = false
        }
    }
}
