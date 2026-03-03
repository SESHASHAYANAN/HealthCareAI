import SwiftUI
import Combine

/// Service that monitors device motion for potential falls
/// and triggers emergency alerts. Uses mock data on Playgrounds.
@Observable
class FallDetectionService: @unchecked Sendable {
    static let shared = FallDetectionService()
    
    var isEnabled = true
    var isMonitoring = false
    var lastFallDetected: Date?
    var fallCount: Int = 0
    var sensitivity: FallSensitivity = .normal
    
    // Alert state
    var showFallAlert = false
    var countdownSeconds = 30
    var countdownActive = false
    
    enum FallSensitivity: String, CaseIterable {
        case low = "Low"
        case normal = "Normal"
        case high = "High"
        
        var threshold: Double {
            switch self {
            case .low: return 4.0    // g-force
            case .normal: return 3.0
            case .high: return 2.0
            }
        }
        
        var description: String {
            switch self {
            case .low: return "Fewer false alarms, may miss subtle falls"
            case .normal: return "Balanced detection for most users"
            case .high: return "More sensitive, may trigger on hard impacts"
            }
        }
    }
    
    // MARK: - Emergency Contacts
    var emergencyContacts: [EmergencyContact] = EmergencyContact.defaults
    
    // MARK: - Medical ID
    var bloodType: String = "B+"
    var organDonor: Bool = false
    var emergencyNotes: String = "Diabetic — may need glucose if unresponsive"
    
    // MARK: - Monitoring
    func startMonitoring() {
        isMonitoring = true
    }
    
    func stopMonitoring() {
        isMonitoring = false
    }
    
    // MARK: - Fall Simulation (for testing)
    func simulateFall() {
        lastFallDetected = Date()
        fallCount += 1
        showFallAlert = true
        startCountdown()
    }
    
    func startCountdown() {
        countdownSeconds = 30
        countdownActive = true
    }
    
    func cancelAlert() {
        countdownActive = false
        showFallAlert = false
        countdownSeconds = 30
    }
    
    func triggerEmergencyCall() {
        countdownActive = false
        // In production: call emergency contacts, share location
    }
    
    func decrementCountdown() {
        guard countdownActive && countdownSeconds > 0 else {
            if countdownActive {
                triggerEmergencyCall()
            }
            return
        }
        countdownSeconds -= 1
    }
}

// MARK: - Emergency Contact Model
struct EmergencyContact: Identifiable, Codable {
    var id = UUID()
    var name: String
    var relationship: String
    var phone: String
    var isPrimary: Bool
    var notify: Bool
    
    static var defaults: [EmergencyContact] {
        [
            EmergencyContact(name: "Ravi Kumar", relationship: "Son", phone: "+91 98765 43210", isPrimary: true, notify: true),
            EmergencyContact(name: "Priya Kumar", relationship: "Daughter-in-law", phone: "+91 98765 43211", isPrimary: false, notify: true),
            EmergencyContact(name: "Dr. Ramesh", relationship: "Family Doctor", phone: "+91 98765 43212", isPrimary: false, notify: true),
        ]
    }
}
