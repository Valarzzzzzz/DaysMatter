//
//  LanguageManager.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/15.
//

import SwiftUI
import Foundation

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system = "system"
    case chinese = "zh-Hans"
    case english = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            return "language.system".localized
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }

    var icon: String {
        switch self {
        case .system:
            return "globe"
        case .chinese:
            return "character.cursor.ibeam"
        case .english:
            return "a.circle.fill"
        }
    }

    var locale: Locale {
        switch self {
        case .system:
            return Locale.current
        case .chinese:
            return Locale(identifier: "zh-Hans")
        case .english:
            return Locale(identifier: "en")
        }
    }
}

class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    @Published var currentLanguage: AppLanguage {
        didSet {
            saveLanguage()
            updateLocale()
            // 强制刷新界面
            objectWillChange.send()
        }
    }

    private let userDefaults = UserDefaults.standard
    private let languageKey = "DaysMatter.AppLanguage"

    init() {
        if let savedLanguage = userDefaults.string(forKey: languageKey),
           let language = AppLanguage(rawValue: savedLanguage) {
            currentLanguage = language
        } else {
            currentLanguage = .system
        }
        updateLocale()
    }

    private func saveLanguage() {
        userDefaults.set(currentLanguage.rawValue, forKey: languageKey)
    }

    func setLanguage(_ language: AppLanguage) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentLanguage = language
        }
    }

    private func updateLocale() {
        // 语言更改后的处理逻辑
        saveLanguage()

        // 强制刷新所有本地化内容
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }

    func localizedString(_ key: String, comment: String = "") -> String {
        if currentLanguage == .system {
            return NSLocalizedString(key, comment: comment)
        }

        let languageCode = currentLanguage.rawValue
        guard let path = Bundle.main.path(forResource: languageCode, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return NSLocalizedString(key, comment: comment)
        }

        return NSLocalizedString(key, bundle: bundle, comment: comment)
    }
}

// MARK: - Localized String Helper
extension String {
    var localized: String {
        return LanguageManager.shared.localizedString(self)
    }

    func localized(_ arguments: CVarArg...) -> String {
        return String(format: LanguageManager.shared.localizedString(self), arguments: arguments)
    }
}

// MARK: - Environment Key for Language Manager
struct LanguageKey: EnvironmentKey {
    static let defaultValue = LanguageManager.shared
}

extension EnvironmentValues {
    var languageManager: LanguageManager {
        get { self[LanguageKey.self] }
        set { self[LanguageKey.self] = newValue }
    }
}