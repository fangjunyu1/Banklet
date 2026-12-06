//
//  ToastViewModifier.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import SwiftUI

struct ToastViewModifier: ViewModifier {
    @Binding var message: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message {
                    ToastView(message: message)
                        .padding(.bottom, 30)
                        .transition(
                            .move(edge: .bottom).combined(with: .opacity)
                        )
                        .task(id: message) {
                            try? await Task.sleep(
                                nanoseconds: 2_000_000_000
                            )

                            guard !Task.isCancelled else { return }

                            withAnimation {
                                self.message = nil
                            }
                        }
                }
            }
            .animation(.easeInOut(duration: 0.25), value: message)
    }
}
