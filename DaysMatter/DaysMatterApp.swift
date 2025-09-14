//
//  DaysMatterApp.swift
//  DaysMatter
//
//  Created by 周嵩 on 2025/9/14.
//

import SwiftUI

@main
struct DaysMatterApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
