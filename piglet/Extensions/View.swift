//
//  View.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import SwiftUI

extension View {
    func toast(toast: Binding<ToastMessage?>) -> some View {
        modifier(ToastViewModifier(toast: toast))
    }
}
