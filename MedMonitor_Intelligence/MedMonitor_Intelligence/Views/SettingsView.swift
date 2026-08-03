//
//  SettingsView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//
//  Built following an accessibility audit that found two real gaps:
//  the tab bar had no VoiceOver labels (fixed in MainTabView), and ~34
//  places used fixed pixel font sizes that ignored the user's Dynamic
//  Type setting (fixed via ScaledFont.swift). This screen documents what
//  the app supports and lets a user preview text scaling live, rather
//  than reinventing controls iOS's own Accessibility settings already own.

import SwiftUI

struct SettingsView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            MedMonitorGradientBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                MedMonitorTitleBar(title: "Settings")

                List {
                    MedMonitorSection(title: "Accessibility") {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Screen reader labels", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Every button and tab in MedMonitor has a VoiceOver label, including icon-only controls like the bottom tab bar.")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.vertical, 4)

                        VStack(alignment: .leading, spacing: 12) {
                            Label("Adjustable text size", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Text throughout the app scales with the text size you've set in iOS Settings → Accessibility → Display & Text Size → Larger Text.")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                            Text("Preview at your current text size")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.6))
                            Text("This is 18pt body text")
                                .medMonitorFont(size: 18, weight: .medium)
                                .foregroundColor(.white)
                        }
                        .padding(.vertical, 4)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: reduceTransparency ? "checkmark.circle.fill" : "info.circle")
                                    .foregroundColor(reduceTransparency ? .green : .white.opacity(0.7))
                                Text(reduceTransparency ? "Reduce Transparency is on" : "Reduce Transparency is off")
                            }
                            Text("MedMonitor respects this iOS setting automatically on supported screens. Change it in iOS Settings → Accessibility → Display & Text Size → Reduce Transparency.")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.vertical, 4)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: reduceMotion ? "checkmark.circle.fill" : "info.circle")
                                    .foregroundColor(reduceMotion ? .green : .white.opacity(0.7))
                                Text(reduceMotion ? "Reduce Motion is on" : "Reduce Motion is off")
                            }
                            Text("Change it in iOS Settings → Accessibility → Motion → Reduce Motion.")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.vertical, 4)
                    }

                    MedMonitorSection(title: "About") {
                        HStack {
                            Text("Version")
                                .foregroundColor(.white)
                            Spacer()
                            Text(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
