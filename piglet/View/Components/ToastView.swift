//
//  ToastView.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import SwiftUI

struct ToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.red)

            Text(LocalizedStringKey(message))
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
    }
}

#Preview {
    ToastView(message: "Camera access is denied.")
}
