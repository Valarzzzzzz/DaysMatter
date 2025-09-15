//
//  EventListView.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI

struct EventListView: View {
    @StateObject private var eventManager = EventManager()
    @ObservedObject private var languageManager = LanguageManager.shared

    @State private var searchText = ""
    @State private var showingAddEvent = false
    @State private var selectedEvent: Event?
    @State private var showingSettings = false

    private var filteredEvents: [Event] {
        eventManager.eventStore.filteredEvents(searchText: searchText)
    }

    private var upcomingEvents: [Event] {
        filteredEvents.filter { !$0.isCompleted && !$0.isPastEvent }
    }

    private var todayEvents: [Event] {
        filteredEvents.filter { $0.isToday && !$0.isCompleted }
    }

    private var pastEvents: [Event] {
        filteredEvents.filter { $0.isPastEvent && !$0.isCompleted }
    }

    private var completedEvents: [Event] {
        filteredEvents.filter { $0.isCompleted }
    }

    var body: some View {
        NavigationView {
            ZStack {
                if eventManager.eventStore.events.isEmpty && searchText.isEmpty {
                    // Empty State - Minimal
                    VStack(spacing: 32) {
                        VStack(spacing: 16) {
                            Circle()
                                .fill(Color.secondary.opacity(0.2))
                                .frame(width: 80, height: 80)
                                .overlay(
                                    Image(systemName: "calendar")
                                        .font(.system(size: 30, weight: .light))
                                        .foregroundColor(.secondary)
                                )

                            VStack(spacing: 8) {
                                LocalizedText("main.empty.title")
                                    .font(.system(size: 20, weight: .medium, design: .rounded))
                                    .foregroundColor(.primary)

                                LocalizedText("main.empty.subtitle")
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                        }

                        Button {
                            showingAddEvent = true
                        } label: {
                            LocalizedText("main.empty.button")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 12)
                                .background(
                                    Capsule()
                                        .fill(Color.accentColor)
                                )
                        }
                    }
                } else {
                    List {
                        if !todayEvents.isEmpty {
                            eventListSection("section.today".localized, events: todayEvents)
                        }

                        if !upcomingEvents.isEmpty {
                            eventListSection("section.upcoming".localized, events: upcomingEvents)
                        }

                        if !pastEvents.isEmpty {
                            eventListSection("section.past".localized, events: pastEvents)
                        }

                        if !completedEvents.isEmpty {
                            eventListSection("section.completed".localized, events: completedEvents)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .localizedNavigationTitle("main.title")
            .navigationBarTitleDisplayMode(.large)
            .localizedSearchable(text: $searchText, prompt: "main.search.placeholder")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingSettings.toggle()
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddEvent = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                    }
                }
            }
            .sheet(isPresented: $showingAddEvent) {
                AddEventView(eventManager: eventManager)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .onDisappear {
                        showingSettings = false
                    }
            }
            .sheet(item: $selectedEvent) { event in
                EventDetailView(event: event, eventManager: eventManager)
            }
        }
        .onChange(of: languageManager.currentLanguage) { _ in
            // Reset any active states when language changes
            showingSettings = false
            showingAddEvent = false
            selectedEvent = nil
        }
    }

    @ViewBuilder
    private func eventListSection(_ title: String, events: [Event]) -> some View {
        Section {
            ForEach(events, id: \.id) { event in
                EventCardView(event: event)
                    .onTapGesture {
                        selectedEvent = event
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteEvent(event)
                        } label: {
                            Label("delete".localized, systemImage: "trash")
                        }

                        Button {
                            eventManager.toggleComplete(event)
                        } label: {
                            Label(
                                event.isCompleted ? "event.incomplete".localized : "event.complete".localized,
                                systemImage: event.isCompleted ? "xmark.circle" : "checkmark.circle"
                            )
                        }
                        .tint(event.isCompleted ? .orange : .green)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
            }
        } header: {
            HStack {
                LocalizedText(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)

                Spacer()

                Text("\(events.count)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.2))
                    .cornerRadius(6)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 8)
            .textCase(nil)
        }
    }

    private func deleteEvent(_ event: Event) {
        withAnimation {
            eventManager.deleteEvent(event)
        }
    }
}

#Preview {
    EventListView()
}