import Foundation
#if canImport(UserNotifications)
import UserNotifications
#endif

// MARK: - Notification Service
// Manages medication reminders, hydration nudges, exercise prompts

@Observable
class NotificationService: @unchecked Sendable {
    static let shared = NotificationService()
    
    var isAuthorized = false
    var scheduledNotifications: [ScheduledNotification] = []
    
    struct ScheduledNotification: Identifiable {
        let id: UUID
        let title: String
        let body: String
        let scheduledTime: Date
        let category: NotificationCategory
        let isActive: Bool
    }
    
    enum NotificationCategory: String {
        case medication = "MEDICATION"
        case hydration = "HYDRATION"
        case exercise = "EXERCISE"
        case achievement = "ACHIEVEMENT"
        case coaching = "COACHING"
    }
    
    // MARK: - Authorization
    func requestAuthorization() async -> Bool {
        #if canImport(UserNotifications)
        do {
            let center = UNUserNotificationCenter.current()
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run { isAuthorized = granted }
            
            if granted {
                await registerNotificationCategories()
            }
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
        #else
        isAuthorized = true
        return true
        #endif
    }
    
    // MARK: - Register Action Categories
    #if canImport(UserNotifications)
    private func registerNotificationCategories() async {
        let takenAction = UNNotificationAction(
            identifier: "MARK_TAKEN",
            title: "✅ Mark as Taken",
            options: .foreground
        )
        let snoozeAction = UNNotificationAction(
            identifier: "SNOOZE_15",
            title: "⏰ Snooze 15 min",
            options: []
        )
        let skipAction = UNNotificationAction(
            identifier: "SKIP_DOSE",
            title: "⏭️ Skip",
            options: .destructive
        )
        
        let medicationCategory = UNNotificationCategory(
            identifier: "MEDICATION",
            actions: [takenAction, snoozeAction, skipAction],
            intentIdentifiers: [],
            options: .customDismissAction
        )
        
        let drinkAction = UNNotificationAction(
            identifier: "LOG_WATER",
            title: "💧 Log 1 Glass",
            options: .foreground
        )
        let hydrationCategory = UNNotificationCategory(
            identifier: "HYDRATION",
            actions: [drinkAction],
            intentIdentifiers: [],
            options: []
        )
        
        let center = UNUserNotificationCenter.current()
        center.setNotificationCategories([medicationCategory, hydrationCategory])
    }
    #endif
    
    // MARK: - Medication Reminders
    func scheduleMedicationReminder(
        medicationName: String,
        dosage: String,
        hour: Int,
        minute: Int,
        instruction: String = ""
    ) {
        let notifId = UUID()
        let notification = ScheduledNotification(
            id: notifId,
            title: "💊 Time for \(medicationName)",
            body: "Take \(dosage) \(medicationName). \(instruction)",
            scheduledTime: Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date(),
            category: .medication,
            isActive: true
        )
        scheduledNotifications.append(notification)
        
        #if canImport(UserNotifications)
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default
        content.categoryIdentifier = "MEDICATION"
        content.userInfo = ["medicationName": medicationName, "dosage": dosage]
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "med_\(notifId.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling medication notification: \(error)")
            }
        }
        #endif
    }
    
    // MARK: - Hydration Reminders
    func scheduleHydrationReminders(intervalHours: Int = 2) {
        let startHour = 9
        let endHour = 20
        
        var hour = startHour
        while hour <= endHour {
            let notifId = UUID()
            let notification = ScheduledNotification(
                id: notifId,
                title: "💧 Time to drink water",
                body: "Drink 1 glass of water to stay hydrated!",
                scheduledTime: Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date(),
                category: .hydration,
                isActive: true
            )
            scheduledNotifications.append(notification)
            
            #if canImport(UserNotifications)
            let content = UNMutableNotificationContent()
            content.title = notification.title
            content.body = notification.body
            content.sound = .default
            content.categoryIdentifier = "HYDRATION"
            
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
            let request = UNNotificationRequest(
                identifier: "hydration_\(notifId.uuidString)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling hydration notification: \(error)")
                }
            }
            #endif
            
            hour += intervalHours
        }
    }
    
    // MARK: - Exercise Reminders
    func scheduleExerciseReminder(hour: Int = 10, minute: Int = 0) {
        let notifId = UUID()
        let notification = ScheduledNotification(
            id: notifId,
            title: "🏃 Time for your exercise",
            body: "Today's plan: Chair exercises + 15-min walk. Let's stay active!",
            scheduledTime: Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date(),
            category: .exercise,
            isActive: true
        )
        scheduledNotifications.append(notification)
        
        #if canImport(UserNotifications)
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "exercise_\(notifId.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling exercise notification: \(error)")
            }
        }
        #endif
    }
    
    // MARK: - Achievement Notification
    func sendAchievementNotification(title: String, badge: String) {
        let notification = ScheduledNotification(
            id: UUID(),
            title: "🏆 Achievement Unlocked!",
            body: "\(badge) \(title). Amazing progress!",
            scheduledTime: Date(),
            category: .achievement,
            isActive: false
        )
        scheduledNotifications.append(notification)
        
        #if canImport(UserNotifications)
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "achievement_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
        #endif
    }
    
    // MARK: - Cancel All
    func cancelAll() {
        scheduledNotifications.removeAll()
        #if canImport(UserNotifications)
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        #endif
    }
    
    // MARK: - Setup Default Schedule for User
    func setupDefaultSchedule(medications: [Medication]) {
        // Medication reminders
        for med in medications {
            for slot in med.schedule {
                scheduleMedicationReminder(
                    medicationName: med.name,
                    dosage: med.dosage,
                    hour: slot.defaultHour,
                    minute: 0,
                    instruction: med.instructions
                )
            }
        }
        
        // Hydration reminders every 2 hours
        scheduleHydrationReminders()
        
        // Morning exercise reminder
        scheduleExerciseReminder()
    }
}
