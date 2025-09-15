//
//  EventManager.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import Foundation
import SwiftUI
import Combine

class EventManager: ObservableObject {
    @Published var eventStore: EventStore
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.eventStore = EventStore()

        // 监听EventStore的变化并转发到EventManager
        eventStore.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    var events: [Event] {
        eventStore.events
    }

    func createEvent(
        title: String,
        targetDate: Date,
        category: String? = nil,
        notes: String? = nil,
        reminderEnabled: Bool = true,
        reminderDays: Int = 1,
        backgroundColor: String = "blue"
    ) -> Event {
        let event = Event(
            title: title,
            targetDate: targetDate,
            category: category,
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderDays: reminderDays,
            backgroundColor: backgroundColor
        )

        eventStore.addEvent(event)
        return event
    }

    func updateEvent(_ event: Event) {
        eventStore.updateEvent(event)
    }

    func deleteEvent(_ event: Event) {
        eventStore.deleteEvent(event)
    }

    func toggleComplete(_ event: Event) {
        eventStore.toggleComplete(event)
    }

    func deleteAllEvents() {
        eventStore.deleteAllEvents()
    }
}