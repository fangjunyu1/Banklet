//
//  ActivitySheetView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/16.
//

import SwiftUI

struct ActivitySheetView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @State private var activityVM = ActivityViewModel()
    @FocusState private var isFocused: Bool
    var body: some View {
        ZStack(alignment: .bottom) {
            // 活动视图
            VStack(alignment: .center,spacing: 0) {
                // 背景图片区域
                ActivitySheetBgView()
                // 内容显示
                ActivityContentView(isFocused: $isFocused)
            }
            // 顶部返回按钮和标题
            ActivityTitleView()
        }
        .ignoresSafeArea()
        .onTapGesture {
            withAnimation {
                isFocused = false
            }
        }
        .environment(activityVM)
    }
}

struct ActivityTitleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title2)
            .fontWeight(.semibold)
            .fixedSize(horizontal: false, vertical: true)
    }
}
struct ActivityFootNoteModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.footnote)
            .foregroundColor(AppColor.gray)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    NavigationStack {
        VStack{}
            .sheet(isPresented: .constant(true)) {
                let vm = ActivityViewModel()
                ActivitySheetView()
                    .environment(vm)
                    .environment(IdleTimerManager.shared)
                    .onAppear {
                        vm.tab = .LifePiggy
                    }
            }
            .environment(\.locale, .init(identifier: "ru"))
    }
}
