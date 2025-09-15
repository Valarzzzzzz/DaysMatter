//
//  DaysMatterWidgetLiveActivity.swift
//  DaysMatterWidget
//
//  Created by 周嵩 on 2025/9/15.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct DaysMatterWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct DaysMatterWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DaysMatterWidgetAttributes.self) { context in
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

extension DaysMatterWidgetAttributes {
    fileprivate static var preview: DaysMatterWidgetAttributes {
        DaysMatterWidgetAttributes(name: "World")
    }
}

extension DaysMatterWidgetAttributes.ContentState {
    fileprivate static var smiley: DaysMatterWidgetAttributes.ContentState {
        DaysMatterWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: DaysMatterWidgetAttributes.ContentState {
         DaysMatterWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: DaysMatterWidgetAttributes.preview) {
   DaysMatterWidgetLiveActivity()
} contentStates: {
    DaysMatterWidgetAttributes.ContentState.smiley
    DaysMatterWidgetAttributes.ContentState.starEyes
}
