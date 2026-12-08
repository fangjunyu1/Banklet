//
//  HomeDetailView.swift
//  piglet
//
//  Created by 方君宇 on 2026/10/29.
//

import SwiftUI
import SwiftData

struct HomeDetailView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    // 当前存钱罐
    var piggyBank: PiggyBank
    let namespace: Namespace.ID
    // 删除存钱罐闭包
    let onDelete: () -> Void
    
    var body: some View {
        // 存钱罐内容
        ScrollView(showsIndicators: false) {
            VStack {
                TabView {
                    // 第一页：存钱罐
                    ZStack {
                        BackgroundImgView()
                        iconView
                            .padding(.top, 100)
                    }
                    ForEach(piggyBank.displayImageFileList, id: \.self) { name in
                        // 显示自定义图片
                        AsyncOutlinedImageView(
                            filename: name
                        )
                    }
                }
                .ignoresSafeArea()
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 禁用默认指示器
                .frame(height: 360)
                
                // 其他详情内容
                VStack {
                    HStack {
                        Spacer()
                    }
                    Spacer()
                    Color.red
                }
                .background {
                    UnevenRoundedRectangle(topLeadingRadius: 20,topTrailingRadius: 20)
                        .fill(Color.blue)
                }
                .cornerRadius(10)
                .ignoresSafeArea()
            }
        }
        .ignoresSafeArea()
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(piggyBank.name)
    }
    
    var iconView: some View {
        // 存钱罐贴纸
        Group {
            if let name = piggyBank.customImageFileName {
                // 显示自定义图片
                AsyncOutlinedImageView(
                    filename: name
                )
            } else {
                // 显示默认图标
                OutlinedImageView(
                    name: piggyBank.getImg
                )
            }
        }
        .frame(maxWidth: 300, maxHeight: 200)
        .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
    }
}

#Preview {
    @Previewable @Namespace var namespace
    
    NavigationView {
        HomeDetailView(
            piggyBank: PiggyBank.PiggyBanks[1],
            namespace: namespace
        ) {
            // 不传递删除逻辑
        }
        .modelContainer(PiggyBank.preview)
        .environment(SoundManager.shared)
        .environment(AppStorageManager.shared)
        .environment(IAPManager.shared)
    }
}


//
// 删除按钮
//
//Button(role: .destructive) {
//    onDelete()
//    dismiss()
//} label: {
//    Text("Delete")
//        .fontWeight(.bold)
//        .lineLimit(1)
//        .minimumScaleFactor(0.8)
//        .padding(.horizontal, 10)
//        .frame(width: 280, height: 60)
//        .foregroundStyle(.red)
//        .background(.white)
//        .cornerRadius(20)
//        .overlay {
//            if colorScheme == .light {
//                RoundedRectangle(cornerRadius: 20)
//                    .stroke(Color.red, lineWidth: 1)
//            }
//        }
//}
