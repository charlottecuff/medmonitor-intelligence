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
    }
}
