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
        ZStack {
            // 存钱罐信息
            ScrollView(showsIndicators: false) {
                VStack {
                    TabView {
                        // 第一页：存钱罐
                        iconView
                            .padding(.top, 100)
                        // 第二页和其他页：展示图片
                        ForEach(piggyBank.displayImageFileList, id: \.self) { name in
                            // 显示自定义图片
//                            AsyncOutlinedImageView(
//                                filename: name
//                            )
                        }
                    }
                    .ignoresSafeArea()
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 禁用默认指示器
                    .frame(height: 340)
                    
                    // 其他详情内容
                    VStack(spacing: 30) {
                        HStack {
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 100)
                        .background(Color("defaultBackground"))
                        .cornerRadius(20)
                        
                        HStack {
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .background(Color("defaultBackground"))
                        .cornerRadius(20)
                    }
                    .padding(.horizontal ,20)
                    .ignoresSafeArea()
                }
            }

            // 底部 TabView
            VStack {
                Spacer()
                HStack {
                    HStack {
                        NavigationLink(destination: {
                            AccessTimesView(piggyBank: piggyBank)
                        }, label: {
                            HStack {
                                Image(systemName: "list.dash")
                                    .imageScale(.medium)
                            }
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundStyle(AppColor.darkGray)
                            .frame(width: 40, height: 30)
                        })
                        
                        Divider()
                            .frame(height: 20)
                        
                        
                        // 取出按钮
                        Button(action: {
                            
                        }, label: {
                            HStack {
                                Image(systemName: "arrow.up.right")
                                    .imageScale(.medium)
                            }
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundStyle(AppColor.darkGray)
                            .frame(width: 40, height: 30)
                        })
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .foregroundStyle(Color("defaultBackground"))
                            .shadow(radius: 1)
                    }
                    Spacer()
                    
                    // 存入按钮
                    Button(action: {
                        
                    }, label: {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.down.left")
                            Text("Deposit")
                        }
                        .font(.headline)
                        .fontWeight(.medium)
                        .padding(.vertical, 16)
                        .frame(width: 200)
                        .foregroundStyle(Color.white)
                        .background(AppColor.appColor)
                        .cornerRadius(16)
                    })
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
                .padding(.horizontal, 16)
                .background(Color("defaultBackground"))
            }
        }
        .edgesIgnoringSafeArea(.top)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(piggyBank.name)
        .background {
            Background()
        }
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
            print("删除存钱罐")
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
