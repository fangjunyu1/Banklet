//
//  View.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import SwiftUI

extension View {
    func toast(message: Binding<String?>) -> some View {
        modifier(ToastViewModifier(message: message))
    }
}
