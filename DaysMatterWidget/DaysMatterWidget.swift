//
//  DaysMatterWidget.swift
//  DaysMatterWidget
//
//  Created by 周嵩 on 2025/9/15.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Entry
struct DaysMatterEntry: TimelineEntry {
    let date: Date
    let upcomingEvents: [Event]
    let todayEvents: [Event]
}

// MARK: - Widget Data Provider
struct DaysMatterProvider: TimelineProvider {
    func placeholder(in context: Context) -> DaysMatterEntry {
        DaysMatterEntry(
            date: Date(),
            upcomingEvents: [],
            todayEvents: []
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (DaysMatterEntry) -> Void) {
        let entry = DaysMatterEntry(
            date: Date(),
            upcomingEvents: [],
            todayEvents: []
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DaysMatterEntry>) -> Void) {
        let currentDate = Date()
        let events = loadEvents()

        let upcomingEvents = events.filter { !$0.isCompleted && !$0.isPastEvent }.prefix(3).map { $0 }
        let todayEvents = events.filter { $0.isToday && !$0.isCompleted }

        let entry = DaysMatterEntry(
            date: currentDate,
            upcomingEvents: Array(upcomingEvents),
            todayEvents: todayEvents
        )

        // 每小时更新一次
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate) ?? currentDate
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func loadEvents() -> [Event] {
        // 使用App Group UserDefaults
        let userDefaults = UserDefaults(suiteName: "group.com.valar.DaysMatter") ?? UserDefaults.standard
        let eventsKey = "DaysMatter.Events"

        guard let data = userDefaults.data(forKey: eventsKey),
              let events = try? JSONDecoder().decode([Event].self, from: data) else {
            print("Widget: No events found in App Group storage")
            return []
        }
        print("Widget: Loaded \(events.count) events from App Group storage")
        return events
    }
}

// MARK: - Widget Views
struct SmallWidgetView: View {
    let entry: DaysMatterEntry

    var body: some View {
        if let firstEvent = entry.upcomingEvents.first ?? entry.todayEvents.first {
            VStack(spacing: 12) {
                Spacer()

                VStack(spacing: 8) {
                    Text(firstEvent.title)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)

                    if firstEvent.isToday {
                        Text("今天")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                    } else {
                        HStack(alignment: .bottom, spacing: 4) {
                            Text("\(abs(firstEvent.daysRemaining))")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(firstEvent.isPastEvent ? .secondary : .primary)

                            Text(firstEvent.isPastEvent ? "已过去" : "天后")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary.opacity(0.8))
                                .textCase(.uppercase)
                        }
                    }
                }

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 8) {
                Image(systemName: "calendar")
                    .font(.system(size: 24, weight: .light))
                    .foregroundColor(.secondary.opacity(0.6))

                Text("暂无事件")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct MediumWidgetView: View {
    let entry: DaysMatterEntry

    var body: some View {
        if !entry.todayEvents.isEmpty || !entry.upcomingEvents.isEmpty {
            VStack(spacing: 16) {
                // Header
                HStack {
                    Text("倒数日")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                    Spacer()
                    Text(DateFormatter.widgetDateFormatter.string(from: entry.date))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.7))
                }

                // Events
                HStack(spacing: 16) {
                    // Today's events
                    if let todayEvent = entry.todayEvents.first {
                        VStack(spacing: 8) {
                            VStack(spacing: 4) {
                                Text("今天")
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(.red)
                                    .textCase(.uppercase)

                                Text(todayEvent.title)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                            }

                            Circle()
                                .fill(.red)
                                .frame(width: 8, height: 8)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Upcoming events
                    ForEach(entry.upcomingEvents.prefix(entry.todayEvents.isEmpty ? 2 : 1), id: \.id) { event in
                        VStack(spacing: 8) {
                            VStack(spacing: 4) {
                                HStack(alignment: .bottom, spacing: 2) {
                                    Text("\(abs(event.daysRemaining))")
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                        .foregroundColor(.primary)

                                    Text(event.isPastEvent ? "已过去" : "天后")
                                        .font(.system(size: 8, weight: .medium, design: .rounded))
                                        .foregroundColor(.secondary.opacity(0.8))
                                        .textCase(.uppercase)
                                }

                                Text(event.title)
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }

                            Rectangle()
                                .fill(Color.secondary.opacity(0.3))
                                .frame(width: 20, height: 2)
                                .cornerRadius(1)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                Spacer()
            }
            .padding(16)
        } else {
            VStack(spacing: 12) {
                Image(systemName: "calendar")
                    .font(.system(size: 28, weight: .light))
                    .foregroundColor(.secondary.opacity(0.6))

                VStack(spacing: 4) {
                    Text("暂无事件")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)

                    Text("在应用中添加重要日子")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.7))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct LargeWidgetView: View {
    let entry: DaysMatterEntry

    var body: some View {
        if !entry.todayEvents.isEmpty || !entry.upcomingEvents.isEmpty {
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("倒数日")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)

                    Spacer()

                    Text(DateFormatter.widgetDateFormatter.string(from: entry.date))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.7))
                }

                // Today's events section
                if !entry.todayEvents.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("今天")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.red)
                            .textCase(.uppercase)
                            .tracking(0.5)

                        ForEach(entry.todayEvents.prefix(2), id: \.id) { event in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(event.title)
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                        .foregroundColor(.primary)
                                        .lineLimit(1)
                                }

                                Spacer()

                                Circle()
                                    .fill(.red)
                                    .frame(width: 10, height: 10)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // Upcoming events section
                if !entry.upcomingEvents.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("即将到来")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.primary.opacity(0.7))
                            .textCase(.uppercase)
                            .tracking(0.5)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                            ForEach(entry.upcomingEvents.prefix(4), id: \.id) { event in
                                VStack(spacing: 8) {
                                    HStack(alignment: .bottom, spacing: 3) {
                                        Text("\(abs(event.daysRemaining))")
                                            .font(.system(size: 20, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)

                                        Text(event.isPastEvent ? "已过去" : "天后")
                                            .font(.system(size: 9, weight: .medium, design: .rounded))
                                            .foregroundColor(.secondary.opacity(0.8))
                                            .textCase(.uppercase)
                                    }

                                    Text(event.title)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                        .multilineTextAlignment(.center)

                                    Rectangle()
                                        .fill(Color.secondary.opacity(0.3))
                                        .frame(height: 2)
                                        .cornerRadius(1)
                                }
                                .padding(.vertical, 8)
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(20)
        } else {
            VStack(spacing: 16) {
                Image(systemName: "calendar")
                    .font(.system(size: 40, weight: .ultraLight))
                    .foregroundColor(.secondary.opacity(0.5))

                VStack(spacing: 6) {
                    Text("暂无事件")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)

                    Text("在应用中添加你的重要日子")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Widget Configuration
struct DaysMatterWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: DaysMatterEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget Definition
struct DaysMatterWidget: Widget {
    let kind: String = "DaysMatterWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DaysMatterProvider()) { entry in
            if #available(iOS 17.0, *) {
                DaysMatterWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                DaysMatterWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("倒数日")
        .description("在桌面上查看你的重要日子倒计时")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let widgetDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter
    }()
}

// MARK: - Preview
#Preview("Small", as: .systemSmall) {
    DaysMatterWidget()
} timeline: {
    DaysMatterEntry(
        date: Date(),
        upcomingEvents: [Event(title: "测试事件", targetDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date())],
        todayEvents: []
    )
}

#Preview("Medium", as: .systemMedium) {
    DaysMatterWidget()
} timeline: {
    DaysMatterEntry(
        date: Date(),
        upcomingEvents: [
            Event(title: "测试事件1", targetDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()),
            Event(title: "测试事件2", targetDate: Calendar.current.date(byAdding: .day, value: 60, to: Date()) ?? Date())
        ],
        todayEvents: []
    )
}

#Preview("Large", as: .systemLarge) {
    DaysMatterWidget()
} timeline: {
    DaysMatterEntry(
        date: Date(),
        upcomingEvents: [
            Event(title: "测试事件1", targetDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()),
            Event(title: "测试事件2", targetDate: Calendar.current.date(byAdding: .day, value: 60, to: Date()) ?? Date()),
            Event(title: "测试事件3", targetDate: Calendar.current.date(byAdding: .day, value: 90, to: Date()) ?? Date())
        ],
        todayEvents: [Event(title: "今天的事件", targetDate: Date())]
    )
}