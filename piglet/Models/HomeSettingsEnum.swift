//
//  SettingsEnum.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/4.
//

import SwiftUI

enum SettingsEnum {
    case toggle(Binding<Bool>, ModelConfigManager)
    case binding(Binding<Bool>)
    case reminder(Binding<Bool>)
    case premium
    case remark(String)
    case none
}

enum SettingsIconEnum {
    case sficon(String)
    case img(String)
}

enum SettingsColorEnum {
    case color(String)
    case line(String,String)
}
