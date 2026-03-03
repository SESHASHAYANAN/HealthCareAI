import Foundation

// MARK: - API Configuration Manager
// Loads API keys securely from .env file or Info.plist
// Never hardcode keys in source code

final class APIConfig: @unchecked Sendable {
    static let shared = APIConfig()
    
    // MARK: - Keys
    private(set) var grokAPIKey: String = ""
    
    // MARK: - Endpoints (using Groq cloud — key prefix gsk_)
    static let grokBaseURL = "https://api.groq.com/openai/v1/chat/completions"
    static let grokModel = "llama-3.1-8b-instant"
    
    private init() {
        loadKeys()
    }
    
    // MARK: - Load Keys
    private func loadKeys() {
        // Priority 1: Info.plist
        if let key = Bundle.main.object(forInfoDictionaryKey: "GROK_API_KEY") as? String,
           !key.isEmpty, !key.hasPrefix("$(") {
            grokAPIKey = key
            return
        }
        
        // Priority 2: ProcessInfo environment
        if let key = ProcessInfo.processInfo.environment["GROK_API_KEY"],
           !key.isEmpty {
            grokAPIKey = key
            return
        }
        
        // Priority 3: .env file in bundle or Documents
        if let key = loadFromEnvFile() {
            grokAPIKey = key
            return
        }
        
        print("⚠️ [APIConfig] No Grok API key found. AI features will use on-device Llama only.")
    }
    
    // MARK: - .env File Loader
    private func loadFromEnvFile() -> String? {
        // Check SPM resource bundle first (Bundle.module), then main bundle
        var bundlePaths: [String] = []
        
        // SPM resource bundle — env file is .copy("../env") in Package.swift
        if let modulePath = Bundle.module.path(forResource: "env", ofType: nil) {
            bundlePaths.append(modulePath)
        }
        
        // Main bundle fallbacks
        bundlePaths += [
            Bundle.main.path(forResource: ".env", ofType: nil),
            Bundle.main.path(forResource: "env", ofType: nil)
        ].compactMap { $0 }
        
        // Check Documents directory
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let docEnvPath = docsDir?.appendingPathComponent(".env").path
        
        let allPaths = bundlePaths + [docEnvPath].compactMap { $0 }
        
        for path in allPaths {
            if let contents = try? String(contentsOfFile: path, encoding: .utf8) {
                let lines = contents.components(separatedBy: .newlines)
                for line in lines {
                    let trimmed = line.trimmingCharacters(in: .whitespaces)
                    if trimmed.hasPrefix("GROK_API_KEY=") {
                        let value = String(trimmed.dropFirst("GROK_API_KEY=".count))
                            .trimmingCharacters(in: .whitespaces)
                            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                        if !value.isEmpty {
                            return value
                        }
                    }
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Validation
    var hasGrokKey: Bool {
        !grokAPIKey.isEmpty
    }
    
    // MARK: - Reload (for runtime key updates)
    func reload() {
        loadKeys()
    }
}
