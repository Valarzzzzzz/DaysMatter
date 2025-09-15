//
//  DaysMatterWidgetExtensionLiveActivity.swift
//  DaysMatterWidgetExtension
//
//  Created by 周嵩 on 2025/9/15.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct DaysMatterWidgetExtensionAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct DaysMatterWidgetExtensionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DaysMatterWidgetExtensionAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension DaysMatterWidgetExtensionAttributes {
    fileprivate static var preview: DaysMatterWidgetExtensionAttributes {
        DaysMatterWidgetExtensionAttributes(name: "World")
    }
}

extension DaysMatterWidgetExtensionAttributes.ContentState {
    fileprivate static var smiley: DaysMatterWidgetExtensionAttributes.ContentState {
        DaysMatterWidgetExtensionAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: DaysMatterWidgetExtensionAttributes.ContentState {
         DaysMatterWidgetExtensionAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: DaysMatterWidgetExtensionAttributes.preview) {
   DaysMatterWidgetExtensionLiveActivity()
} contentStates: {
    DaysMatterWidgetExtensionAttributes.ContentState.smiley
    DaysMatterWidgetExtensionAttributes.ContentState.starEyes
}
