//
//  ToastView.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import SwiftUI

struct ToastMessage: Identifiable {
    let id = UUID()
    let message: String
    let status: ToastStatus
}

enum ToastStatus {
    case success
    case error
    case warning
    case info
}

struct ToastView: View {
    let message: String
    let status: ToastStatus
    
    private var icon: String {
        switch status {
        case .success:
            "checkmark.circle.fill"
        case .error:
            "xmark.circle.fill"
        case .warning:
            "exclamationmark.triangle.fill"
        case .info:
            "info.circle.fill"
        }
    }
    
    private var tint: Color {
        switch status {
        case .success:
                .green
        case .error:
                .red
        case .warning:
                .orange
        case .info:
                .blue
        }
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(tint)
            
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
    ToastView(message: "Camera access is denied.", status: .success)
}
