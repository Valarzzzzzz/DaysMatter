//
//  SettingsView.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var languageManager = LanguageManager.shared

    @State private var showingAbout = false

    var body: some View {
        NavigationView {
            Form {
                // Theme Section
                themeSection

                // Language Section
                languageSection

                // Notification Section
                notificationSection

                // Data Section
                dataSection

                // About Section
                aboutSection
            }
            .navigationTitle("settings".localized)
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .localizedUpdate()
        .id(themeManager.currentTheme)
    }

    @ViewBuilder
    private var themeSection: some View {
        Section("settings.appearance".localized) {
            ForEach(AppTheme.allCases) { theme in
                Button(action: {
                    themeManager.setTheme(theme)
                }) {
                    HStack {
                        Image(systemName: theme.icon)
                            .foregroundColor(.blue)
                            .frame(width: 24)

                        Text(theme.displayName)
                            .foregroundColor(.primary)

                        Spacer()

                        if themeManager.currentTheme == theme {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var languageSection: some View {
        Section("settings.language".localized) {
            ForEach(AppLanguage.allCases) { language in
                Button(action: {
                    if languageManager.currentLanguage != language {
                        languageManager.setLanguage(language)
                    }
                }) {
                    HStack {
                        Image(systemName: language.icon)
                            .foregroundColor(.blue)
                            .frame(width: 24)

                        LanguageDisplayText(language: language)
                            .foregroundColor(.primary)

                        Spacer()

                        if languageManager.currentLanguage == language {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var notificationSection: some View {
        Section("settings.notifications".localized) {
            HStack {
                Image(systemName: "bell")
                    .foregroundColor(.orange)
                    .frame(width: 24)
                Text("notification.permission".localized)
                Spacer()
                Text(notificationStatusText)
                    .foregroundColor(notificationStatusColor)
            }

            if notificationManager.authorizationStatus != .authorized {
                Button("notification.request".localized) {
                    Task {
                        await notificationManager.requestPermission()
                    }
                }
                .foregroundColor(.blue)
            }

        }
    }

    @ViewBuilder
    private var dataSection: some View {
        Section("settings.data".localized) {
            NavigationLink {
                DataManagementView()
            } label: {
                HStack {
                    Image(systemName: "folder")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    Text("settings.data".localized)
                }
            }
        }
    }

    @ViewBuilder
    private var aboutSection: some View {
        Section("settings.about".localized) {
            Button(action: {
                showingAbout = true
            }) {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    Text("about".localized)
                        .foregroundColor(.primary)
                    Spacer()
                }
            }

            HStack {
                Image(systemName: "app.badge")
                    .foregroundColor(.green)
                    .frame(width: 24)
                Text("about.version".localized)
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
        }
    }

    private var notificationStatusText: String {
        switch notificationManager.authorizationStatus {
        case .authorized:
            return "notification.status.authorized".localized
        case .denied:
            return "notification.status.denied".localized
        case .notDetermined:
            return "notification.status.not.determined".localized
        case .provisional:
            return "notification.status.authorized".localized
        case .ephemeral:
            return "notification.status.authorized".localized
        @unknown default:
            return "notification.status.not.determined".localized
        }
    }

    private var notificationStatusColor: Color {
        switch notificationManager.authorizationStatus {
        case .authorized:
            return .green
        case .denied:
            return .red
        case .notDetermined:
            return .orange
        case .provisional:
            return .blue
        case .ephemeral:
            return .blue
        @unknown default:
            return .gray
        }
    }
}


struct DataManagementView: View {
    @StateObject private var eventManager = EventManager()
    @StateObject private var themeManager = ThemeManager.shared
    @State private var showingDeleteAllAlert = false

    var body: some View {
        Form {
            Section("data.statistics".localized) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    Text("data.total.events".localized)
                    Spacer()
                    Text("\(eventManager.eventStore.eventCount)")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Image(systemName: "checkmark.circle")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    Text("data.completed.events".localized)
                    Spacer()
                    Text("\(eventManager.eventStore.completedEventCount)")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.orange)
                        .frame(width: 24)
                    Text("data.active.events".localized)
                    Spacer()
                    Text("\(eventManager.eventStore.activeEventCount)")
                        .foregroundColor(.secondary)
                }
            }

            Section("data.operations".localized) {
                Button(action: {
                    showingDeleteAllAlert = true
                }) {
                    HStack {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                            .frame(width: 24)
                        Text("data.delete.all".localized)
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .navigationTitle("settings.data".localized)
        .navigationBarTitleDisplayMode(.inline)
        .alert("data.delete.confirm.title".localized, isPresented: $showingDeleteAllAlert) {
            Button("delete".localized, role: .destructive) {
                deleteAllData()
            }
            Button("cancel".localized, role: .cancel) { }
        } message: {
            Text("data.delete.confirm.message".localized)
        }
        .id(themeManager.currentTheme)
    }

    private func deleteAllData() {
        withAnimation {
            eventManager.deleteAllEvents()
        }
    }
}

struct AboutView: View {
    @StateObject private var themeManager = ThemeManager.shared

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // App Icon and Name
                    VStack(spacing: 16) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)

                        Text("倒数日")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("记录你的重要时刻")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }

                    // Version Info
                    VStack(spacing: 8) {
                        Text("版本 1.0.0")
                            .font(.title3)
                            .fontWeight(.medium)

                        Text("Build 1")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    // Description
                    VStack(alignment: .leading, spacing: 16) {
                        Text("功能特色")
                            .font(.title2)
                            .fontWeight(.bold)

                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(icon: "plus.circle", title: "事件管理", description: "添加、编辑、删除重要日子")
                            FeatureRow(icon: "bell", title: "智能提醒", description: "自定义提醒时间，不错过重要时刻")
                            FeatureRow(icon: "folder", title: "分类管理", description: "多种分类，让事件井井有条")
                            FeatureRow(icon: "magnifyingglass", title: "快速搜索", description: "快速找到你要查找的事件")
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)

                    // Developer Info
                    VStack(spacing: 8) {
                        Text("© 2025 DaysMatter")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("适配 iOS 15+")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
        }
        .id(themeManager.currentTheme)
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}

// Custom component for language display that responds to language changes
struct LanguageDisplayText: View {
    let language: AppLanguage
    @ObservedObject private var languageManager = LanguageManager.shared

    var body: some View {
        Text(displayText)
    }

    private var displayText: String {
        switch language {
        case .system:
            return "language.system".localized
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }
}

#Preview {
    SettingsView()
}