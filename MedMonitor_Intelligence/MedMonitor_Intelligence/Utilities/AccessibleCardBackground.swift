//
//  AccessibleCardBackground.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//
//  Several cards across the app use a translucent background
//  (Color(...).opacity(0.5), .ultraThinMaterial) purely for visual style.
//  For a user with iOS's Reduce Transparency setting on, this
//  swaps to a fully opaque version of the same colour when that setting
//  is on, rather than the app silently ignoring it.

import SwiftUI

private struct AccessibleCardBackgroundModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let color: Color
    let translucentOpacity: Double

    func body(content: Content) -> some View {
        content.background(color.opacity(reduceTransparency ? 1.0 : translucentOpacity))
    }
}

extension View {
    func medMonitorCardBackground(_ color: Color = Color(red: 0/255, green: 94/255, blue: 184/255), opacity: Double = 0.5) -> some View {
        modifier(AccessibleCardBackgroundModifier(color: color, translucentOpacity: opacity))
    }
}
