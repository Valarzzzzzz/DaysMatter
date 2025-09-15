//
//  AddEventView.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI

struct AddEventView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var languageManager = LanguageManager.shared

    let eventManager: EventManager
    let event: Event?

    @State private var title = ""
    @State private var targetDate = Date()
    @State private var selectedCategory = EventCategory.personal
    @State private var notes = ""
    @State private var reminderEnabled = true
    @State private var reminderDays: Int = 1

    private var isEditing: Bool { event != nil }
    private var navigationTitle: String { isEditing ? "edit.event.title".localized : "add.event.title".localized }
    private var saveButtonTitle: String { isEditing ? "save".localized : "create".localized }

    private var currentLocale: Locale {
        switch languageManager.currentLanguage {
        case .system:
            return Locale.current
        case .chinese:
            return Locale(identifier: "zh-Hans")
        case .english:
            return Locale(identifier: "en")
        }
    }

    init(eventManager: EventManager, event: Event? = nil) {
        self.eventManager = eventManager
        self.event = event
    }

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Title Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("event.form.title".localized)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)

                        TextField("event.form.title.placeholder".localized, text: $title)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .padding(16)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(12)
                    }

                    // Date Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("event.form.date".localized)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)

                        DatePicker(
                            "",
                            selection: $targetDate,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.compact)
                        .environment(\.locale, currentLocale)
                        .overlay(
                            HStack {
                                Image(systemName: "calendar")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.accentColor)

                                LocalizedDateText(date: targetDate)
                                    .font(.system(size: 18, weight: .medium, design: .rounded))
                                    .foregroundColor(.primary)

                                Spacer()

                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .strokeBorder(Color.accentColor.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .allowsHitTesting(false)
                        )
                    }

                    // Category Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("event.form.category".localized)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(EventCategory.allCases) { category in
                                    Button {
                                        selectedCategory = category
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: category.icon)
                                                .font(.system(size: 14, weight: .medium))
                                            Text(category.displayName)
                                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(
                                            selectedCategory == category ?
                                            Color.accentColor : Color.secondary.opacity(0.2)
                                        )
                                        .foregroundColor(
                                            selectedCategory == category ?
                                            .white : .primary
                                        )
                                        .cornerRadius(20)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }

                    // Notes Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("event.form.notes.optional".localized)
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)

                        TextField("event.form.notes.placeholder".localized, text: $notes, axis: .vertical)
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .lineLimit(3...6)
                            .padding(16)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(12)
                    }

                    // Reminder Section
                    VStack(alignment: .leading, spacing: 16) {
                        Toggle("event.form.reminder.enable".localized, isOn: $reminderEnabled)
                            .font(.system(size: 16, weight: .medium, design: .rounded))

                        if reminderEnabled {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("event.form.reminder.time".localized)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.secondary)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        reminderOption("reminder.same.day".localized, value: 0)
                                        reminderOption("reminder.1.day".localized, value: 1)
                                        reminderOption("reminder.3.days".localized, value: 3)
                                        reminderOption("reminder.7.days".localized, value: 7)
                                        reminderOption("reminder.30.days".localized, value: 30)
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.secondary.opacity(0.05))
                    .cornerRadius(12)
                }
                .padding(20)
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("cancel".localized) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(saveButtonTitle) {
                        saveEvent()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            loadEventData()
        }
        .localizedUpdate()
    }

    private func loadEventData() {
        guard let event = event else { return }

        title = event.title
        targetDate = event.targetDate
        selectedCategory = EventCategory.from(string: event.category)
        notes = event.notes ?? ""
        reminderEnabled = event.reminderEnabled
        reminderDays = event.reminderDays
    }

    private func saveEvent() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        if let existingEvent = event {
            // Edit existing event - create a new event with updated data but same ID
            let updatedEvent = Event(
                id: existingEvent.id,
                title: trimmedTitle,
                targetDate: targetDate,
                category: selectedCategory.rawValue,
                notes: notes.isEmpty ? nil : notes,
                reminderEnabled: reminderEnabled,
                reminderDays: reminderDays
            )

            eventManager.updateEvent(updatedEvent)
        } else {
            // Create new event
            _ = eventManager.createEvent(
                title: trimmedTitle,
                targetDate: targetDate,
                category: selectedCategory.rawValue,
                notes: notes.isEmpty ? nil : notes,
                reminderEnabled: reminderEnabled,
                reminderDays: reminderDays
            )
        }

        dismiss()
    }

    @ViewBuilder
    private func reminderOption(_ text: String, value: Int) -> some View {
        Button {
            reminderDays = value
        } label: {
            Text(text)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    reminderDays == value ?
                    Color.accentColor : Color.secondary.opacity(0.2)
                )
                .foregroundColor(
                    reminderDays == value ?
                    .white : .primary
                )
                .cornerRadius(16)
        }
    }
}

// Custom component for localized date display
struct LocalizedDateText: View {
    let date: Date
    @ObservedObject private var languageManager = LanguageManager.shared

    var body: some View {
        Text(formattedDate)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()

        // Set locale based on current language
        switch languageManager.currentLanguage {
        case .system:
            formatter.locale = Locale.current
        case .chinese:
            formatter.locale = Locale(identifier: "zh-Hans")
        case .english:
            formatter.locale = Locale(identifier: "en")
        }

        // Use different date styles for different languages
        switch languageManager.currentLanguage {
        case .chinese, .system where Locale.current.identifier.hasPrefix("zh"):
            formatter.dateFormat = "yyyy年M月d日"
        default:
            formatter.dateStyle = .long
            formatter.timeStyle = .none
        }

        return formatter.string(from: date)
    }
}

#Preview("Add Event") {
    AddEventView(eventManager: EventManager())
}

#Preview("Edit Event") {
    let sampleEvent = Event(
        title: "测试事件",
        targetDate: Date(),
        category: "personal"
    )

    return AddEventView(eventManager: EventManager(), event: sampleEvent)
}