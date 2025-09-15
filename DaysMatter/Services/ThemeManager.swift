//
//  ThemeManager.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI
import Foundation

enum AppTheme: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            return "theme.system".localized
        case .light:
            return "theme.light".localized
        case .dark:
            return "theme.dark".localized
        }
    }

    var icon: String {
        switch self {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max"
        case .dark:
            return "moon"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var currentTheme: AppTheme {
        didSet {
            saveTheme()
        }
    }

    private let userDefaults = UserDefaults.standard
    private let themeKey = "DaysMatter.AppTheme"

    init() {
        if let savedTheme = userDefaults.string(forKey: themeKey),
           let theme = AppTheme(rawValue: savedTheme) {
            currentTheme = theme
        } else {
            currentTheme = .system
        }
    }

    private func saveTheme() {
        userDefaults.set(currentTheme.rawValue, forKey: themeKey)
    }

    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
    }
}

// MARK: - Theme Colors Extension
extension Color {
    static let theme = ThemeColors()
}

struct ThemeColors {
    // Primary colors that adapt to dark/light mode
    let primary = Color.primary
    let secondary = Color.secondary
    let background = Color(.systemBackground)
    let secondaryBackground = Color(.secondarySystemBackground)
    let groupedBackground = Color(.systemGroupedBackground)
    let secondaryGroupedBackground = Color(.secondarySystemGroupedBackground)

    // Custom colors for the app
    let cardBackground = Color(.systemBackground)
    let cardShadow = Color.black.opacity(0.1)

    // Category colors that work in both modes
    let categoryBlue = Color.blue
    let categoryOrange = Color.orange
    let categoryGreen = Color.green
    let categoryRed = Color.red
    let categoryPink = Color.pink
    let categoryPurple = Color.purple
    let categoryCyan = Color.cyan
    let categoryGray = Color.gray

    // Status colors
    let upcomingEvent = Color.blue
    let todayEvent = Color.red
    let pastEvent = Color.gray
    let completedEvent = Color.green
}

// MARK: - Dynamic Type Support
extension Font {
    static let theme = ThemeFonts()
}

struct ThemeFonts {
    let largeTitle = Font.largeTitle
    let title = Font.title
    let title2 = Font.title2
    let title3 = Font.title3
    let headline = Font.headline
    let subheadline = Font.subheadline
    let body = Font.body
    let callout = Font.callout
    let footnote = Font.footnote
    let caption = Font.caption
    let caption2 = Font.caption2

    // Custom app fonts
    let eventTitle = Font.headline.weight(.semibold)
    let eventDate = Font.subheadline
    let eventNote = Font.caption
    let daysCount = Font.title2.weight(.bold)
}