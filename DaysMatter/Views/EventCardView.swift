//
//  EventCardView.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI

struct EventCardView: View {
    let event: Event

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top section with title and days
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(event.title)
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.primary)
                        .lineLimit(2)

                    Text(event.displayDate)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.8))
                }

                Spacer()

                // Days counter - clean and minimal
                VStack(spacing: 4) {
                    if event.isToday {
                        Text("今天")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(.red)
                            )
                    } else {
                        Text("\(abs(event.daysRemaining))")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(event.isPastEvent ? .secondary : .primary)

                        Text(event.isPastEvent ? "已过去" : "剩余天数")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary.opacity(0.7))
                            .textCase(.uppercase)
                            .tracking(0.5)
                    }
                }
                .frame(minWidth: 60)
            }

        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 0.5)
        )
        .scaleEffect(event.isCompleted ? 0.98 : 1.0)
        .opacity(event.isCompleted ? 0.6 : 1.0)
    }
}

#Preview {
    VStack(spacing: 16) {
        EventCardView(event: Event(
            title: "春节假期",
            targetDate: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date(),
            category: "personal"
        ))

        EventCardView(event: Event(
            title: "今天的重要事件",
            targetDate: Date(),
            category: "work"
        ))

        EventCardView(event: Event(
            title: "已完成的项目",
            targetDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
            category: "study",
            reminderEnabled: false,
            isCompleted: true
        ))
    }
    .padding()
    .background(.regularMaterial)
}