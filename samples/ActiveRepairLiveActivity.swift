// Excerpt from fixin for iOS's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

// ActiveRepairLiveActivity.swift
// The step someone is on, where they can see it with the phone locked or another
// app open. `ActiveRepairController` in the app starts, updates and ends it.

import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

/// The extension doesn't have the app's theme. These are `FixinBrand.Color.blue`
/// and `blueLight`, the second being the one that's readable as text on black.
private enum ActiveRepairStyle {
    static let blue = Color(red: 0x37 / 255, green: 0x47 / 255, blue: 0xDF / 255)
    static let blueLight = Color(red: 0x8B / 255, green: 0x95 / 255, blue: 0xF2 / 255)
    static let symbol = "wrench.and.screwdriver.fill"
}

struct ActiveRepairLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ActiveRepairAttributes.self) { context in
            ActiveRepairCard(attributes: context.attributes, progress: context.state)
                // The app is dark-only, and the card keeps to that whatever the
                // phone's setting is.
                .environment(\.colorScheme, .dark)
                .activityBackgroundTint(Color.black.opacity(0.8))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: ActiveRepairStyle.symbol)
                        .font(.title3)
                        .foregroundStyle(ActiveRepairStyle.blueLight)
                        .padding(.leading, 6)
                        .accessibilityHidden(true)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if !context.state.isFinished {
                        StepCount(progress: context.state)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ActiveRepairStyle.blueLight)
                            .padding(.trailing, 6)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ActiveRepairStepRow(attributes: context.attributes, progress: context.state)
                        .padding(.horizontal, 6)
                        .padding(.top, 4)
                }
            } compactLeading: {
                CompactLeading(progress: context.state)
            } compactTrailing: {
                CompactTrailing(progress: context.state)
            } minimal: {
                ProgressRing(progress: context.state)
            }
            .keylineTint(ActiveRepairStyle.blueLight)
        }
    }
}
