//
//  MedMonitorSection.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/07/2026.
//
//  Reusable Form/List section carrying the app's theme: a white header
//  and a dark blue row background, matching the logo's dark blue
//  (#005EB8). Drop this in anywhere a Section("Title") { ... } would go.

import SwiftUI

struct MedMonitorSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        Section(header: Text(title).foregroundColor(.white)) {
            content
        }
        .listRowBackground(Color(red: 0/255, green: 94/255, blue: 184/255))
        .foregroundColor(.white)
        .listRowSeparatorTint(.white)
    }
}

#Preview {
    Form {
        MedMonitorSection(title: "About You") {
            TextField("Age", text: .constant(""))
        }
    }
}
