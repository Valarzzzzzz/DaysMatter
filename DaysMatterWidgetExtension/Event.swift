//
//  Event.swift
//  DaysMatterWidgetExtension
//
//  Created by 周嵩 on 2025/9/15.
//

import Foundation
import SwiftUI

// 简化的Event数据模型 - Widget Extension版本
struct Event: Identifiable, Codable {
    var id: UUID
    var title: String
    var targetDate: Date
    var createdDate: Date
    var category: String?
    var notes: String?
    var reminderEnabled: Bool
    var reminderDays: Int
    var backgroundColor: String?
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, targetDate: Date, category: String? = nil, notes: String? = nil, reminderEnabled: Bool = true, reminderDays: Int = 1, backgroundColor: String? = "blue", isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.targetDate = targetDate
        self.createdDate = Date()
        self.category = category
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderDays = reminderDays
        self.backgroundColor = backgroundColor
        self.isCompleted = isCompleted
    }
}

// MARK: - Computed Properties
extension Event {
    var daysRemaining: Int {
        let calendar = Calendar.current
        let now = Date()
        let targetDateStartOfDay = calendar.startOfDay(for: targetDate)
        let nowStartOfDay = calendar.startOfDay(for: now)

        let components = calendar.dateComponents([.day], from: nowStartOfDay, to: targetDateStartOfDay)
        return components.day ?? 0
    }

    var isPastEvent: Bool {
        return daysRemaining < 0
    }

    var isToday: Bool {
        return daysRemaining == 0
    }

    var formattedDaysText: String {
        let days = abs(daysRemaining)

        if isToday {
            return "今天"
        } else if isPastEvent {
            return "已过去\(days)天"
        } else {
            return "还有\(days)天"
        }
    }

    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: targetDate)
    }
}