//
//  FontModifier.swift
//  piglet
//
//  Created by 方君宇 on 2026/10/22.
//
// ======================
// MARK: 文字样式
// ======================


import SwiftUI

// 大型标题
struct LargeTitleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.largeTitle)
            .fontWeight(.bold)
            .multilineTextAlignment(.center)
    }
}

// 普通标题
struct TitleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title)
            .fontWeight(.medium)
            .multilineTextAlignment(.center)
    }
}

// 二级标题
struct Title2Modifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title2)
            .fontWeight(.medium)
            .multilineTextAlignment(.center)
    }
}

// 三级标题
struct Title3Modifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title3)
            .fontWeight(.medium)
            .multilineTextAlignment(.center)
    }
}

// 灰色详细信息内容文字
struct TitleInfoModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.subheadline)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(width: 80, alignment: .leading)
    }
}

// 灰色详细信息内容文字
struct FootInfoModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.footnote)
            .foregroundStyle(.gray)
    }
}

// 灰色注释文字
struct FootNoteModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.footnote)
            .foregroundStyle(.gray)
            .multilineTextAlignment(.center)
    }
}

struct FootNoteModifier1: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.footnote)
            .foregroundStyle(.gray)
            .multilineTextAlignment(.leading)
    }
}
