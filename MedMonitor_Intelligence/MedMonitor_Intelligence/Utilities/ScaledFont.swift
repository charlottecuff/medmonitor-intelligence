//
//  ScaledFont.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//
//  An accessibility audit found ~34 places across the app using a fixed
//  pixel font size (.font(.system(size:))), which — unlike the semantic
//  styles (.title, .body, .caption) used elsewhere — does not scale when
//  a user increases their system text size. @ScaledMetric is the
//  supported way to keep a specific designed base size while still
//  respecting Dynamic Type, without changing the app's visual hierarchy
//  the way switching everything to semantic styles would.

import SwiftUI

private struct ScaledFontModifier: ViewModifier {
    @ScaledMetric private var scaledSize: CGFloat
    let weight: Font.Weight
    let design: Font.Design

    init(size: CGFloat, weight: Font.Weight, design: Font.Design) {
        self._scaledSize = ScaledMetric(wrappedValue: size)
        self.weight = weight
        self.design = design
    }

    func body(content: Content) -> some View {
        content.font(.system(size: scaledSize, weight: weight, design: design))
    }
}

extension View {
    // Drop-in replacement for .font(.system(size:weight:design:)) that
    // scales with the user's Dynamic Type text size setting.
    func medMonitorFont(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> some View {
        modifier(ScaledFontModifier(size: size, weight: weight, design: design))
    }
}
