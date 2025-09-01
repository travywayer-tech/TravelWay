//
//  UIComponents.swift
//  TravellerApp
//
//  Created by D K on 26.08.2025.
//

import SwiftUI

struct PrimaryButton: View {
    var title: String
    var systemImage: String? = nil
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage = systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .fontWeight(.bold)
            }
            .foregroundColor(.appBackground)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.accent)
            .cornerRadius(16)
        }
    }
}

struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        TextField(placeholder, text: $text)
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
            .foregroundColor(.primaryText)
            .accentColor(.accent)
    }
}
