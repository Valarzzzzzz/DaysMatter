//
//  DaysMatterWidgetExtension.swift
//  DaysMatterWidgetExtension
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
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .font(.title2)
                    .foregroundColor(.blue)
                Spacer()
            }

            if let firstEvent = entry.upcomingEvents.first ?? entry.todayEvents.first {
                VStack(alignment: .leading, spacing: 4) {
                    Text(firstEvent.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(2)

                    Text(firstEvent.formattedDaysText)
                        .font(.caption)
                        .foregroundColor(firstEvent.isToday ? .red : .blue)
                        .fontWeight(.medium)
                }
            } else {
                Text("暂无事件")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

struct MediumWidgetView: View {
    let entry: DaysMatterEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("倒数日")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }

            if !entry.todayEvents.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("今天")
                        .font(.caption)
                        .foregroundColor(.red)
                        .fontWeight(.medium)

                    ForEach(entry.todayEvents.prefix(1), id: \.id) { event in
                        HStack {
                            Text(event.title)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .lineLimit(1)
                            Spacer()
                            Text("🎉")
                                .font(.caption)
                        }
                    }
                }
            }

            if !entry.upcomingEvents.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("即将到来")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .fontWeight(.medium)

                    ForEach(entry.upcomingEvents.prefix(2), id: \.id) { event in
                        HStack {
                            Text(event.title)
                                .font(.subheadline)
                                .lineLimit(1)
                            Spacer()
                            Text("\(abs(event.daysRemaining))\(event.isPastEvent ? "天前" : "天后")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            if entry.todayEvents.isEmpty && entry.upcomingEvents.isEmpty {
                Text("暂无事件")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

struct LargeWidgetView: View {
    let entry: DaysMatterEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("倒数日")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Text(DateFormatter.widgetDateFormatter.string(from: entry.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if !entry.todayEvents.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("今天")
                            .font(.subheadline)
                            .foregroundColor(.red)
                            .fontWeight(.semibold)
                        Spacer()
                    }

                    ForEach(entry.todayEvents.prefix(2), id: \.id) { event in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .lineLimit(1)
                                if let category = event.category {
                                    Text(category)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            Text("🎉")
                                .font(.title3)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            if !entry.upcomingEvents.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("即将到来")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                            .fontWeight(.semibold)
                        Spacer()
                    }

                    ForEach(entry.upcomingEvents.prefix(4), id: \.id) { event in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title)
                                    .font(.subheadline)
                                    .lineLimit(1)
                                if let category = event.category {
                                    Text(category)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(abs(event.daysRemaining))")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                Text(event.isPastEvent ? "天前" : "天后")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            if entry.todayEvents.isEmpty && entry.upcomingEvents.isEmpty {
                VStack {
                    Image(systemName: "calendar.badge.plus")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("暂无事件")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("在应用中添加你的重要日子")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding()
        .background(Color(.systemBackground))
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
struct DaysMatterWidgetExtension: Widget {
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
    DaysMatterWidgetExtension()
} timeline: {
    DaysMatterEntry(
        date: Date(),
        upcomingEvents: [Event(title: "测试事件", targetDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date())],
        todayEvents: []
    )
}

#Preview("Medium", as: .systemMedium) {
    DaysMatterWidgetExtension()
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
    DaysMatterWidgetExtension()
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