//
//  ActivitySheetBackground.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/16.
//

import SwiftUI

struct ActivitySheetBgView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var activityVM: ActivityViewModel
    
    var body: some View {
        let imgOpacity = colorScheme == .light ? 0 : 0.3
        ZStack {
            // 背景图片
            ZStack {
                Color.black
                Rectangle()
                    .overlay {
                        // 背景图片
                        Image(activityVM.tab.image)
                            .resizable()
                            .scaledToFill()
                            .overlay {
                                Color.black
                                    .opacity(imgOpacity)
                            }
                    }
                    .frame(minHeight: 400)
                    .padding(.bottom, -20)
            }
            SheetView()
        }
    }
}

private struct SheetView: View {
    @EnvironmentObject var activityVM: ActivityViewModel
    var body: some View {
        VStack {
            // 人生存钱罐
            if activityVM.tab == .LifePiggy {
                LifeSavingsView()
            } else if activityVM.tab == .LifeFund {
                // 生活存钱罐
                LifeFundView()
            }
        }
    }
}

#Preview {
    NavigationStack {
        VStack{}
            .sheet(isPresented: .constant(true)) {
                ActivitySheetView()
                    .environment(AppStorageManager.shared)
                    .environment(SoundManager.shared)
                    .environment(ActivityViewModel())
            }
    }
}

