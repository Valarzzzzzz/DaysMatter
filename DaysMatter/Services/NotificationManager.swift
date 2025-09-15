//
//  NotificationManager.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import Foundation
import UserNotifications

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private init() {
        checkAuthorizationStatus()
    }

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                self.authorizationStatus = granted ? .authorized : .denied
            }
            return granted
        } catch {
            print("Failed to request notification permission: \(error)")
            await MainActor.run {
                self.authorizationStatus = .denied
            }
            return false
        }
    }

    private func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
            }
        }
    }

    func scheduleNotification(for event: Event) async {
        guard event.reminderEnabled else { return }

        await cancelNotification(for: event)

        let center = UNUserNotificationCenter.current()
        let identifier = "event_\(event.id.uuidString)"

        let content = UNMutableNotificationContent()
        content.title = "倒数日提醒"
        content.body = generateNotificationBody(for: event)
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "EVENT_REMINDER"

        let triggerDate = calculateTriggerDate(for: event)

        // Only schedule if the trigger date is in the future
        guard triggerDate > Date() else { return }

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
            print("Scheduled notification for event: \(event.title) at \(triggerDate)")
        } catch {
            print("Failed to schedule notification for event \(event.title): \(error)")
        }
    }

    func cancelNotification(for event: Event) async {
        let identifier = "event_\(event.id.uuidString)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        print("Cancelled notification for event: \(event.title)")
    }

    func updateNotifications(for events: [Event]) async {
        for event in events {
            if event.reminderEnabled && !event.isCompleted {
                await scheduleNotification(for: event)
            } else {
                await cancelNotification(for: event)
            }
        }
    }

    private func generateNotificationBody(for event: Event) -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day], from: now, to: event.targetDate)
        let daysRemaining = components.day ?? 0

        let eventDate = DateFormatter().string(from: event.targetDate)

        if daysRemaining == 0 {
            return "🎉 \(event.title) 就是今天！(\(eventDate))"
        } else if daysRemaining == 1 {
            return "⏰ \(event.title) 明天就要到了！(\(eventDate))"
        } else if daysRemaining > 0 {
            return "📅 \(event.title) 还有 \(daysRemaining) 天 (\(eventDate))"
        } else {
            return "📅 \(event.title) 已经过去了 \(abs(daysRemaining)) 天"
        }
    }

    private func calculateTriggerDate(for event: Event) -> Date {
        let calendar = Calendar.current
        let reminderDays = event.reminderDays

        if reminderDays == 0 {
            // Same day reminder at 9 AM
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: event.targetDate) ?? event.targetDate
        } else {
            // Days before reminder at 9 AM
            let reminderDate = calendar.date(byAdding: .day, value: -reminderDays, to: event.targetDate) ?? event.targetDate
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: reminderDate) ?? reminderDate
        }
    }

    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }

    func setupNotificationCategories() {
        let eventCategory = UNNotificationCategory(
            identifier: "EVENT_REMINDER",
            actions: [],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([eventCategory])
    }
}

// MARK: - EventManager Extension for Notifications
extension EventManager {
    func createEventWithNotification(
        title: String,
        targetDate: Date,
        category: String? = nil,
        notes: String? = nil,
        reminderEnabled: Bool = true,
        reminderDays: Int = 1,
        backgroundColor: String = "blue"
    ) async -> Event {
        let event = createEvent(
            title: title,
            targetDate: targetDate,
            category: category,
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderDays: reminderDays,
            backgroundColor: backgroundColor
        )

        if reminderEnabled {
            await NotificationManager.shared.scheduleNotification(for: event)
        }

        return event
    }

    func updateEventWithNotification(_ event: Event) async {
        updateEvent(event)

        if event.reminderEnabled && !event.isCompleted {
            await NotificationManager.shared.scheduleNotification(for: event)
        } else {
            await NotificationManager.shared.cancelNotification(for: event)
        }
    }

    func deleteEventWithNotification(_ event: Event) async {
        await NotificationManager.shared.cancelNotification(for: event)
        deleteEvent(event)
    }
}