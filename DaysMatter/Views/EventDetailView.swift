//
//  EventDetailView.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI

struct EventDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let event: Event
    let eventManager: EventManager

    @State private var showingEditView = false
    @State private var showingDeleteAlert = false

    private var category: EventCategory {
        EventCategory.from(string: event.category)
    }

    init(event: Event, eventManager: EventManager) {
        self.event = event
        self.eventManager = eventManager
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Simple Header
                    VStack(spacing: 16) {
                        Text(event.title)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .padding(.top, 20)

                        HStack(spacing: 8) {
                            Image(systemName: category.icon)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            Text(category.displayName)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(12)
                    }

                    // Date Info Section
                    dateInfoSection

                    // Details Section
                    if let notes = event.notes, !notes.isEmpty {
                        detailsSection
                    }

                    // Reminder Section
                    reminderSection

                    // Actions Section
                    actionsSection

                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("close".localized) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("edit".localized) {
                        showingEditView = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditView) {
            AddEventView(eventManager: eventManager, event: event)
        }
        .alert("detail.delete.confirm.title".localized, isPresented: $showingDeleteAlert) {
            Button("delete".localized, role: .destructive) {
                deleteEvent()
            }
            Button("cancel".localized, role: .cancel) { }
        } message: {
            Text("detail.delete.confirm.message".localized)
        }
        .localizedUpdate()
    }


    @ViewBuilder
    private var dateInfoSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("detail.date.info".localized)
                    .font(.headline)
                Spacer()
            }

            VStack(spacing: 12) {
                // Target Date
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    Text("detail.target.date".localized)
                        .fontWeight(.medium)
                    Spacer()
                    Text(event.displayDate)
                        .foregroundColor(.secondary)
                }

                Divider()

                // Days Remaining
                HStack {
                    Image(systemName: event.isPastEvent ? "clock.arrow.circlepath" : "hourglass")
                        .foregroundColor(event.isToday ? .red : event.isPastEvent ? .gray : .orange)
                        .frame(width: 24)
                    Text(event.isPastEvent ? "detail.past".localized : event.isToday ? "detail.today".localized : "detail.countdown".localized)
                        .fontWeight(.medium)
                    Spacer()

                    VStack(alignment: .trailing) {
                        Text(event.formattedDaysText)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(event.isToday ? .red : .primary)

                        if event.isToday {
                            Text("🎉")
                                .font(.caption)
                        }
                    }
                }

                Divider()

                // Created Date
                HStack {
                    Image(systemName: "plus.circle")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    Text("detail.created.date".localized)
                        .fontWeight(.medium)
                    Spacer()
                    Text(formatDate(event.createdDate))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }

    @ViewBuilder
    private var detailsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("detail.notes".localized)
                    .font(.headline)
                Spacer()
            }

            HStack {
                Image(systemName: "note.text")
                    .foregroundColor(.purple)
                    .frame(width: 24)
                VStack(alignment: .leading) {
                    Text(event.notes ?? "")
                        .font(.body)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }

    @ViewBuilder
    private var reminderSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("detail.reminder.settings".localized)
                    .font(.headline)
                Spacer()
            }

            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "bell")
                        .foregroundColor(event.reminderEnabled ? .orange : .gray)
                        .frame(width: 24)
                    Text("detail.reminder.status".localized)
                        .fontWeight(.medium)
                    Spacer()
                    Text(event.reminderEnabled ? "detail.reminder.enabled".localized : "detail.reminder.disabled".localized)
                        .foregroundColor(event.reminderEnabled ? .green : .secondary)
                }

                if event.reminderEnabled {
                    Divider()

                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        Text("detail.reminder.time".localized)
                            .fontWeight(.medium)
                        Spacer()
                        Text(reminderText(for: event.reminderDays))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }

    @ViewBuilder
    private var actionsSection: some View {
        VStack(spacing: 16) {
            Button(action: {
                eventManager.toggleComplete(event)
            }) {
                HStack(spacing: 12) {
                    Image(systemName: event.isCompleted ? "xmark.circle" : "checkmark.circle")
                        .font(.system(size: 16, weight: .medium))
                    Text(event.isCompleted ? "event.mark.incomplete".localized : "event.mark.completed".localized)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .foregroundColor(event.isCompleted ? .orange : .green)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill((event.isCompleted ? Color.orange : Color.green).opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder((event.isCompleted ? Color.orange : Color.green).opacity(0.3), lineWidth: 1)
                        )
                )
            }

            Button(action: {
                showingDeleteAlert = true
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                    Text("delete".localized)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .foregroundColor(.red)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.red.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color.red.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter.string(from: date)
    }

    private func reminderText(for days: Int) -> String {
        switch days {
        case 0:
            return "当天提醒"
        case 1:
            return "提前1天"
        case 3:
            return "提前3天"
        case 7:
            return "提前1周"
        case 30:
            return "提前1个月"
        default:
            return "提前\(days)天"
        }
    }

    private func deleteEvent() {
        eventManager.deleteEvent(event)
        dismiss()
    }
}

#Preview {
    let sampleEvent = Event(
        title: "测试事件",
        targetDate: Date(),
        category: "personal",
        notes: "这是一个测试事件",
        reminderDays: 1
    )

    return EventDetailView(event: sampleEvent, eventManager: EventManager())
}