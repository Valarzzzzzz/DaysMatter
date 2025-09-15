//
//  DaysMatterApp.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI

@main
struct DaysMatterApp: App {
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var languageManager = LanguageManager.shared

    init() {
        NotificationManager.shared.setupNotificationCategories()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(themeManager)
                .environmentObject(languageManager)
                .environment(\.languageManager, languageManager)
                .preferredColorScheme(themeManager.currentTheme.colorScheme)
                .task {
                    _ = await NotificationManager.shared.requestPermission()
                }
        }
    }
}
