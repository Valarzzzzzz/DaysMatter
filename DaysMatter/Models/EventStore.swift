//
//  EventStore.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import Foundation
import SwiftUI

class EventStore: ObservableObject {
    @Published var events: [Event] = []

    private let userDefaults: UserDefaults
    private let eventsKey = "DaysMatter.Events"
    private static let appGroupID = "group.com.valar.DaysMatter"

    init() {
        // 使用App Group UserDefaults，如果失败则使用标准UserDefaults
        self.userDefaults = UserDefaults(suiteName: Self.appGroupID) ?? UserDefaults.standard
        print("EventStore: Using UserDefaults with App Group: \(Self.appGroupID)")

        // 清理可能存在的标准UserDefaults中的旧数据
        if UserDefaults.standard.object(forKey: eventsKey) != nil {
            print("EventStore: Found old data in standard UserDefaults, removing...")
            UserDefaults.standard.removeObject(forKey: eventsKey)
        }

        loadEvents()
    }

    // MARK: - CRUD Operations

    func addEvent(_ event: Event) {
        events.append(event)
        print("EventStore: Added event '\(event.title)', total events: \(events.count)")
        saveEvents()
    }

    func updateEvent(_ updatedEvent: Event) {
        if let index = events.firstIndex(where: { $0.id == updatedEvent.id }) {
            events[index] = updatedEvent
            saveEvents()
        }
    }

    func deleteEvent(_ event: Event) {
        let beforeCount = events.count
        events.removeAll { $0.id == event.id }
        print("EventStore: Deleted event '\(event.title)', events before: \(beforeCount), after: \(events.count)")
        saveEvents()
    }

    func toggleComplete(_ event: Event) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index].isCompleted.toggle()
            saveEvents()
        }
    }

    // MARK: - Persistence

    private func saveEvents() {
        if let encoded = try? JSONEncoder().encode(events) {
            userDefaults.set(encoded, forKey: eventsKey)
            print("EventStore: Saved \(events.count) events to UserDefaults")
        } else {
            print("EventStore: Failed to encode events for saving")
        }
    }

    private func loadEvents() {
        if let data = userDefaults.data(forKey: eventsKey),
           let decoded = try? JSONDecoder().decode([Event].self, from: data) {
            events = decoded
            print("EventStore: Loaded \(events.count) events from UserDefaults")
        } else {
            print("EventStore: No saved events found or failed to decode")
        }
    }

    // MARK: - Filtering

    func filteredEvents(searchText: String) -> [Event] {
        if searchText.isEmpty {
            return events.sorted { $0.targetDate < $1.targetDate }
        } else {
            return events.filter { event in
                event.title.localizedCaseInsensitiveContains(searchText) ||
                (event.notes?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (event.category?.localizedCaseInsensitiveContains(searchText) ?? false)
            }.sorted { $0.targetDate < $1.targetDate }
        }
    }

    var upcomingEvents: [Event] {
        events.filter { !$0.isCompleted && !$0.isPastEvent }.sorted { $0.targetDate < $1.targetDate }
    }

    var todayEvents: [Event] {
        events.filter { $0.isToday && !$0.isCompleted }.sorted { $0.targetDate < $1.targetDate }
    }

    var pastEvents: [Event] {
        events.filter { $0.isPastEvent && !$0.isCompleted }.sorted { $0.targetDate > $1.targetDate }
    }

    var completedEvents: [Event] {
        events.filter { $0.isCompleted }.sorted { $0.targetDate > $1.targetDate }
    }

    // MARK: - Data Management

    func deleteAllEvents() {
        events.removeAll()
        saveEvents()
    }

    var eventCount: Int {
        events.count
    }

    var completedEventCount: Int {
        events.filter { $0.isCompleted }.count
    }

    var activeEventCount: Int {
        events.filter { !$0.isCompleted }.count
    }
}