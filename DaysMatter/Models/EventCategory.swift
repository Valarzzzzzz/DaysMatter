//
//  EventCategory.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import Foundation
import SwiftUI

enum EventCategory: String, CaseIterable, Identifiable {
    case personal = "个人"
    case work = "工作"
    case study = "学习"
    case holiday = "节日"
    case health = "健康"
    case family = "家庭"
    case travel = "旅行"
    case other = "其他"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .personal:
            return "category.personal".localized
        case .work:
            return "category.work".localized
        case .study:
            return "category.study".localized
        case .holiday:
            return "category.holiday".localized
        case .health:
            return "category.health".localized
        case .family:
            return "category.family".localized
        case .travel:
            return "category.travel".localized
        case .other:
            return "category.other".localized
        }
    }

    var icon: String {
        switch self {
        case .personal:
            return "person.fill"
        case .work:
            return "briefcase.fill"
        case .study:
            return "book.fill"
        case .holiday:
            return "star.fill"
        case .health:
            return "heart.fill"
        case .family:
            return "house.fill"
        case .travel:
            return "airplane"
        case .other:
            return "folder.fill"
        }
    }

    var color: Color {
        switch self {
        case .personal:
            return .blue
        case .work:
            return .orange
        case .study:
            return .green
        case .holiday:
            return .red
        case .health:
            return .pink
        case .family:
            return .purple
        case .travel:
            return .cyan
        case .other:
            return .gray
        }
    }

    static func from(string: String?) -> EventCategory {
        guard let string = string else { return .other }
        return EventCategory(rawValue: string) ?? .other
    }
}