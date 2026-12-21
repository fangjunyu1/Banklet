//
//  ToastViewModifier.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import SwiftUI

struct ToastViewModifier: ViewModifier {
    @Binding var toast: ToastMessage?
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    ToastView(
                        message: toast.message,
                        status: toast.status
                    )
                    .padding(.bottom, 80)
                    .transition(
                        .move(edge: .bottom).combined(with: .opacity)
                    )
                    .task(id: toast.id) {
                        try? await Task.sleep(
                            nanoseconds: 2_000_000_000
                        )
                        
                        guard !Task.isCancelled else { return }
                        
                        withAnimation {
                            self.toast = nil
                        }
                    }
                }
            }
            .animation(.easeInOut(duration: 0.25), value: toast?.id)
            .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
