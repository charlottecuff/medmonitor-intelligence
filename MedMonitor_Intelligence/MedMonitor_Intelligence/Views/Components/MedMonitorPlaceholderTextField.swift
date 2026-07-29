//
//  MedMonitorPlaceholderTextField.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 08/07/2026.
//

import Foundation
import SwiftUI

struct MedMonitorPlaceholderTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    // Defaults to the placeholder, but can be overridden — needed anywhere
    // two fields share the same placeholder text (e.g. Password and
    // Confirm Password both show "••••••••••"), since accessibility
    // identifiers must be unique for UI tests to target the right field.
    var accessibilityId: String? = nil

    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 16)
            }
            Group {
                if isSecure {
                    SecureField("", text: $text)
                        // Without this, iOS overlays its own "Automatic
                        // Strong Password" suggestion UI on top of the
                        // field, which can intercept typed/synthesized
                        // input before it reaches this view's binding —
                        // .oneTimeCode is Apple's documented way to opt a
                        // SecureField out of that suggestion.
                        .textContentType(.oneTimeCode)
                } else {
                    TextField("", text: $text)
                }
            }
            .padding()
            .foregroundColor(.black)
        }
        .frame(height: 50)
        .background(Color.white)
        .cornerRadius(12)
        .accessibilityIdentifier(accessibilityId ?? placeholder)
    }
}
