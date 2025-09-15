//
//  LocalizedView.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/15.
//

import SwiftUI

struct LocalizedViewModifier: ViewModifier {
    @ObservedObject private var languageManager = LanguageManager.shared

    func body(content: Content) -> some View {
        content
            .onChange(of: languageManager.currentLanguage) { _ in
                // Just trigger a refresh without changing the view identity
            }
    }
}

extension View {
    func localizedUpdate() -> some View {
        modifier(LocalizedViewModifier())
    }
}

// Helper View for localized text that updates automatically
struct LocalizedText: View {
    let key: String
    @ObservedObject private var languageManager = LanguageManager.shared

    init(_ key: String) {
        self.key = key
    }

    var body: some View {
        Text(key.localized)
    }
}

// Helper for navigation title that updates automatically
struct LocalizedNavigationTitle: ViewModifier {
    let titleKey: String
    @ObservedObject private var languageManager = LanguageManager.shared

    func body(content: Content) -> some View {
        content
            .navigationTitle(titleKey.localized)
    }
}

// Helper for searchable placeholder that updates automatically
struct LocalizedSearchable: ViewModifier {
    @Binding var text: String
    let promptKey: String
    @ObservedObject private var languageManager = LanguageManager.shared

    func body(content: Content) -> some View {
        content
            .searchable(text: $text, prompt: promptKey.localized)
    }
}

extension View {
    func localizedNavigationTitle(_ titleKey: String) -> some View {
        modifier(LocalizedNavigationTitle(titleKey: titleKey))
    }

    func localizedSearchable(text: Binding<String>, prompt promptKey: String) -> some View {
        modifier(LocalizedSearchable(text: text, promptKey: promptKey))
    }
}