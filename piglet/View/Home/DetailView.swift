//
//  DetailView.swift
//  piglet
//
//  Created by 方君宇 on 2026/10/29.
//

import SwiftUI
import SwiftData
import StoreKit

// 交易类型
enum TradeType: Int, Identifiable {
    var id: Int {
        self.rawValue
    }
    case deposit
    case withdraw
}

struct DetailView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(AppStorageManager.self) var appStorage
    
    @State private var tradeStatus:TradeType? = nil
    @State private var toast: ToastMessage?
    
    // 当前存钱罐
    var piggyBank: PiggyBank
    let namespace: Namespace.ID
    // 删除存钱罐闭包
    let onDelete: () -> Void
    
    private var records: [SavingsRecord] {
        piggyBank.records ?? []
    }
    
    // 调用评分弹窗
    func requestAppReview() {
        guard !appStorage.isRatingWindow else {
            return
        }

        SKStoreReviewController.requestReview()
        appStorage.isRatingWindow = true
    }
    
    var body: some View {
        // 存钱罐内容
        ZStack {
            // 存钱罐信息
            ScrollView(showsIndicators: false) {
                VStack {
                    // 图片区域
                    imageSection
                    // 当前余额
                    balanceSection
                    // 存钱进度
                    progressSection
                    // 存钱概览
                    statisticsSection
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
                            tradeStatus = .withdraw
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
                        tradeStatus = .deposit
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
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .toast(toast: $toast)
        .edgesIgnoringSafeArea(.top)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(piggyBank.name)
        
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    // PiggyBankInfoView(piggyBank: piggyBank)
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
        }
        .sheet(item: $tradeStatus) { status in
            NavigationStack {
                // 存取视图
                TradeView(piggyBank: piggyBank, status: status) { result in
                    switch result {
                    case .invalidAmount:
                        toast = ToastMessage(message: "Invalid Amount", status: .error)
                        
                    case .insufficientCurrentBalance:
                        
                        toast = ToastMessage(message: "Insufficient Balance", status: .error)
                        
                    case .piggyBankFull:
                        toast = ToastMessage(message: "Piggy Bank Full", status: .error)
                        
                    case .deposited(let actualAmount):
                        let amount = actualAmount.formatted(.number.precision(.fractionLength(2)))
                        toast = ToastMessage(message: String(localized: "Deposited \(amount)"), status: .success)
                        // 调用评分弹窗
                        requestAppReview()
                        
                    case .withdrawn(let actualAmount):
                        let amount = actualAmount.formatted(.number.precision(.fractionLength(2)))
                        toast = ToastMessage(message: String(localized: "Withdrawn \(amount)"), status: .success)
                    }
                }
                .presentationDetents([.height(700), .large])
                .presentationDragIndicator(.visible)
            }
        }
        .background {
            Background()
        }
    }
    
    // MARK: 图片区域
    var imageSection: some View {
        TabView {
            // 第一页：存钱罐
            // 存钱罐贴纸
            piggyBank.iconImageView
                .frame(maxWidth: 300, maxHeight: 200)
                .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
                .padding(.top, 100)
            // 第二页和其他页：展示图片
            ForEach(piggyBank.displayImageFileList, id: \.self) { name in
                // 显示自定义图片
                AsyncImageView(
                    filename: name
                )
            }
        }
        .ignoresSafeArea()
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 禁用默认指示器
        .frame(height: 340)
    }
    
    // MARK: 当前余额
    var balanceSection: some View {
        Text(verbatim: "123")
    }
    
    // MARK: 存钱进度
    var progressSection: some View {
        Text(verbatim: "存钱进度")
    }
    
    // MARK: 存钱概览
    var statisticsSection: some View {
        Text(verbatim: "存钱概览")
    }
}

#Preview {
    @Previewable @Namespace var namespace
    
    NavigationView {
        DetailView(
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
        .environment(ModelConfigManager.shared)    // 加载 iCloud 配置环境
        .environment(IdleTimerManager.shared)
        .modelContainer(ModelContainerManager.shared.container)   // 加载 iCloud 容器环境
    }
}
