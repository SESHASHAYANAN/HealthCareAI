import Foundation

// MARK: - Grok AI Service (xAI)
// Cloud-based AI backend using Grok API
// Fallback: on-device Llama → Grok → cached response
// All calls are async with proper error handling and offline caching

@Observable
class GrokService: @unchecked Sendable {
    static let shared = GrokService()
    
    // MARK: - State
    enum ServiceState {
        case idle
        case generating
        case error(String)
    }
    
    var state: ServiceState = .idle
    var isAvailable: Bool { APIConfig.shared.hasGrokKey }
    
    // MARK: - Cache
    private var responseCache: [String: CachedResponse] = [:]
    
    private struct CachedResponse: Codable {
        let response: String
        let timestamp: Date
        let promptHash: String
    }
    
    // MARK: - Configuration
    private let maxRetries = 2
    private let timeoutInterval: TimeInterval = 15
    
    private init() {
        loadCache()
    }
    
    // MARK: - Generate Response
    func generate(
        prompt: String,
        systemPrompt: String,
        maxTokens: Int = 256,
        language: String = "English"
    ) async throws -> String {
        guard isAvailable else {
            throw GrokError.noAPIKey
        }
        
        state = .generating
        
        let fullSystemPrompt = """
        \(systemPrompt)
        
        IMPORTANT RULES:
        - Respond in \(language).
        - Keep responses short, crisp, and warm.
        - Use simple words suitable for elderly users.
        - No medical jargon. Use analogies when possible.
        - Limit to 2-3 sentences unless asked for more.
        """
        
        let requestBody = GrokRequest(
            model: APIConfig.grokModel,
            messages: [
                GrokMessage(role: "system", content: fullSystemPrompt),
                GrokMessage(role: "user", content: prompt)
            ],
            max_tokens: maxTokens,
            temperature: 0.7,
            stream: false
        )
        
        let cacheKey = hashPrompt(systemPrompt + prompt)
        
        var lastError: Error?
        for attempt in 0..<maxRetries {
            do {
                let response = try await makeRequest(body: requestBody)
                
                // Cache successful response
                cacheResponse(response, forKey: cacheKey)
                
                state = .idle
                return response
            } catch {
                lastError = error
                if attempt < maxRetries - 1 {
                    try? await Task.sleep(for: .milliseconds(500 * (attempt + 1)))
                }
            }
        }
        
        // Fallback to cache
        if let cached = responseCache[cacheKey] {
            state = .idle
            return cached.response
        }
        
        state = .error(lastError?.localizedDescription ?? "Unknown error")
        throw lastError ?? GrokError.requestFailed
    }
    
    // MARK: - Streaming Generation
    func generateStream(
        prompt: String,
        systemPrompt: String,
        maxTokens: Int = 256,
        language: String = "English"
    ) -> AsyncStream<String> {
        AsyncStream { continuation in
            Task {
                do {
                    let response = try await generate(
                        prompt: prompt,
                        systemPrompt: systemPrompt,
                        maxTokens: maxTokens,
                        language: language
                    )
                    // Simulate streaming for consistent UX
                    let words = response.split(separator: " ")
                    for (i, word) in words.enumerated() {
                        let text = (i == 0 ? "" : " ") + String(word)
                        continuation.yield(text)
                        try? await Task.sleep(for: .milliseconds(30))
                    }
                } catch {
                    continuation.yield("[Error: \(error.localizedDescription)]")
                }
                continuation.finish()
            }
        }
    }
    
    // MARK: - HTTP Request
    private func makeRequest(body: GrokRequest) async throws -> String {
        guard let url = URL(string: APIConfig.grokBaseURL) else {
            throw GrokError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(APIConfig.shared.grokAPIKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = timeoutInterval
        
        let encoder = JSONEncoder()
        request.httpBody = try encoder.encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw GrokError.requestFailed
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw GrokError.httpError(statusCode: httpResponse.statusCode, body: errorBody)
        }
        
        let decoder = JSONDecoder()
        let grokResponse = try decoder.decode(GrokResponse.self, from: data)
        
        guard let content = grokResponse.choices.first?.message.content else {
            throw GrokError.noContent
        }
        
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Caching
    private var cacheFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("grok_cache.json")
    }
    
    private func cacheResponse(_ response: String, forKey key: String) {
        let cached = CachedResponse(response: response, timestamp: Date(), promptHash: key)
        responseCache[key] = cached
        saveCache()
    }
    
    private func saveCache() {
        // Keep only last 50 entries
        if responseCache.count > 50 {
            let sorted = responseCache.sorted { $0.value.timestamp > $1.value.timestamp }
            responseCache = Dictionary(uniqueKeysWithValues: Array(sorted.prefix(50)))
        }
        
        if let data = try? JSONEncoder().encode(responseCache) {
            try? data.write(to: cacheFileURL)
        }
    }
    
    private func loadCache() {
        guard let data = try? Data(contentsOf: cacheFileURL),
              let cached = try? JSONDecoder().decode([String: CachedResponse].self, from: data) else {
            return
        }
        // Only keep entries from last 7 days
        let cutoff = Date().addingTimeInterval(-7 * 24 * 3600)
        responseCache = cached.filter { $0.value.timestamp > cutoff }
    }
    
    private func hashPrompt(_ prompt: String) -> String {
        // Simple hash for cache key
        var hash: UInt64 = 5381
        for char in prompt.utf8 {
            hash = ((hash << 5) &+ hash) &+ UInt64(char)
        }
        return String(hash, radix: 16)
    }
    
    // MARK: - Connectivity Check
    var isOnline: Bool {
        // Simple connectivity check
        guard let url = URL(string: "https://api.x.ai") else { return false }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        request.httpMethod = "HEAD"
        // We can't do sync check easily; assume online if we have a key
        return isAvailable
    }
}

// MARK: - Request/Response Models
private struct GrokRequest: Codable {
    let model: String
    let messages: [GrokMessage]
    let max_tokens: Int
    let temperature: Double
    let stream: Bool
}

private struct GrokMessage: Codable {
    let role: String
    let content: String
}

private struct GrokResponse: Codable {
    let choices: [GrokChoice]
}

private struct GrokChoice: Codable {
    let message: GrokResponseMessage
}

private struct GrokResponseMessage: Codable {
    let content: String
}

// MARK: - Errors
enum GrokError: LocalizedError {
    case noAPIKey
    case invalidURL
    case requestFailed
    case httpError(statusCode: Int, body: String)
    case noContent
    case offline
    
    var errorDescription: String? {
        switch self {
        case .noAPIKey: return "No Grok API key configured. Please add GROK_API_KEY to .env file."
        case .invalidURL: return "Invalid API URL."
        case .requestFailed: return "Grok API request failed."
        case .httpError(let code, let body): return "Grok API error (\(code)): \(body)"
        case .noContent: return "Grok returned empty response."
        case .offline: return "No internet connection. Using cached data."
        }
    }
}

// MARK: - Prompt Templates for Grok
extension GrokService {
    
    static let medicalQAPrompt = """
    You are a friendly health assistant for elderly Indian patients.
    Answer health questions in 2-3 sentences. Avoid medical jargon.
    Use simple analogies they can relate to. Be warm and reassuring.
    Always remind them to consult their doctor for serious concerns.
    """
    
    static let healthyChefPrompt = """
    You are a warm, friendly healthy Indian chef. The user has a health condition 
    (Type 2 Diabetes, Hypertension). Suggest simple, tasty modifications to 
    traditional Indian dishes. Keep suggestions positive — say "add more veggies" 
    not "stop eating rice". Limit to 10 words. Be warm and encouraging.
    """
    
    static let healthPlanPrompt = """
    You are a health coach for an elderly Indian woman with Type 2 Diabetes, 
    Hypertension, and Arthritis. Give 3 actionable tips (diet, exercise, medication).
    Use bullet points. Keep each tip to one sentence. Be encouraging.
    """
    
    static let activityCoachPrompt = """
    You are a gentle activity coach for an elderly person with arthritis.
    Give short, encouraging messages about their daily activity.
    Reference their actual step count. Keep to 1-2 sentences.
    Example: "You walked 800 steps yesterday. Let's try for 1000 today – just 2 more minutes!"
    """
    
    static let leaderboardPraisePrompt = """
    Generate warm, culturally appropriate Indian praise for an elderly person's 
    health achievement. Use references like tulsi leaf, peacock feather, 
    sunrise, lotus. Keep to one sentence. Be very warm and encouraging.
    """
    
    static let carePlanPrompt = """
    You are a care plan generator for an elderly Indian woman with Type 2 Diabetes,
    Hypertension, Arthritis. Create daily plans with South Indian vegetarian meals,
    gentle exercises, and medication schedules. Be specific with times and portions.
    """
    
    static let weeklyReportPrompt = """
    You are a health report generator. Summarize the week's health data for an 
    elderly diabetic patient. Highlight achievements, areas for improvement, and 
    set goals for next week. Use emoji. Be encouraging and warm.
    """
}
