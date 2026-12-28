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
    @Environment(\.requestReview) private var requestReview
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(AppStorageManager.self) var appStorage
    @Environment(\.openURL) private var openURL
    
    @State private var tradeStatus:TradeType? = nil
    @State private var toast: ToastMessage?
    @State private var displayedBalance: Double?    // 显示金额
    
    // 当前存钱罐
    var piggyBankItem: PiggyBankItem
    let namespace: Namespace.ID
    // 删除存钱罐闭包
    let onDelete: () -> Void
    
    private var records: [SavingsRecord] {
        piggyBankItem.piggyBank.records ?? []
    }
    
    // 调用评分弹窗
    func requestAppReview() {
        print("尝试调用评分弹窗")
        guard !appStorage.isRatingWindow else {
            print("已经调用过评分弹窗，不再重复调用")
            return
        }
        // 触发评分请求
        print("尝试触发评分请求")
        requestReview()
        print("触发评分请求失败")
        
        print("给 AppStorage 赋值")
        // 设置评分弹窗属性
        appStorage.isRatingWindow = true
    }
    
    var body: some View {
        
        // 存钱罐信息
        ScrollView(showsIndicators: false) {
            VStack {
                // 图片区域
                imageSection
                VStack {
                    // 当前余额
                    balanceSection(balance: displayedBalance ?? piggyBankItem.statistics.currentBalance)
                    // 存钱进度
                    progressSection
                    // 存钱概览
                    statisticsSection
                    // 定期存款
                    fixedDepositSection
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 20)
            .padding(.bottom, 30)
        }
        .background(Background())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    InformationView(piggyBank: piggyBankItem.piggyBank)
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomBar
        }
        .toast(toast: $toast)
        .navigationTitle(piggyBankItem.piggyBank.name)
        .navigationBarTitleDisplayMode(.inline)
        
        // MARK: 存取金额弹窗
        
        .sheet(item: $tradeStatus, onDismiss: {
            let newBalance = piggyBankItem.piggyBank.calculateStatistics().currentBalance
            
            withAnimation(.easeInOut(duration: 0.5)) {
                displayedBalance = newBalance
            }
            
        }) { status in
            NavigationStack {
                // 存取视图
                TradeView(piggyBankItem: piggyBankItem, status: status) { result in
                    switch result {
                    case .invalidAmount:
                        toast = ToastMessage(message: "Invalid Amount", status: .error)
                        
                    case .insufficientCurrentBalance:
                        
                        toast = ToastMessage(message: "Insufficient Balance", status: .error)
                        
                    case .piggyBankFull:
                        toast = ToastMessage(message: "Piggy Bank Full", status: .error)
                        
                    case .deposited(let amount):
                        let value = amount.formatted(.number.precision(.fractionLength(2)))
                        toast = ToastMessage(message: String(localized: "Deposited \(value)"), status: .success)
                        // 调用评分弹窗
                        requestAppReview()
                        
                    case .withdrawn(let amount):
                        let value = amount.formatted(.number.precision(.fractionLength(2)))
                        toast = ToastMessage(message: String(localized: "Withdrawn \(value)"), status: .success)
                    }
                }
                .presentationDetents([.height(700), .large])
                .presentationDragIndicator(.visible)
            }
        }
    }
    
    // MARK: 图片区域
    var imageSection: some View {
        TabView {
            // 第一页：存钱罐
            // 存钱罐贴纸
            piggyBankItem.piggyBank.iconImageView
                .frame(maxWidth: 300, maxHeight: 200)
                .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
            // 第二页和其他页：展示图片
            ForEach(piggyBankItem.piggyBank.displayImageFileList, id: \.self) { name in
                // 显示自定义图片
                AsyncImageView(
                    filename: name
                )
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 禁用默认指示器
        .frame(height: 240)
    }
    
    // MARK: 当前余额
    func balanceSection(balance: Double) -> some View {
        VStack(spacing: 10) {
            Text("Current Balance")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .tracking(1.2)
            
            Text("\(Currency.currencySymbol) \(balance.formattedWithTwoDecimalPlaces())")
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .contentTransition(.numericText(value: balance))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .animation(.easeInOut(duration: 0.5), value: balance)
        }
        .onAppear {
            if displayedBalance == nil {
                displayedBalance = piggyBankItem.piggyBank.currentBalance
            }
        }
    }
    
    // MARK: 存钱进度
    var progressSection: some View {
        Text(verbatim: "存钱进度")
    }
    
    // MARK: 存钱概览
    var statisticsSection: some View {
        Text(verbatim: "存钱概览")
    }
    
    // MARK: 定期存款
    var fixedDepositSection: some View {
        Text(verbatim: "定期存款")
    }
    
    // MARK: 底部 Bar
    var bottomBar: some View {
        // 底部 TabView
        HStack(spacing: 12) {
            // 存取记录页面
            NavigationLink(destination: {
                AccessTimesView(piggyBank: piggyBankItem.piggyBank)
            }, label: {
                Image(systemName: "list.dash")
                    .font(.headline)
                    .foregroundStyle(AppColor.darkGray)
                    .frame(width: 52, height: 52)
            })
            
            // 取出按钮
            Button(action: {
                tradeStatus = .withdraw
            }, label: {
                Image(systemName: "arrow.up.right")
                    .font(.headline)
                    .foregroundStyle(AppColor.darkGray)
                    .frame(width: 52, height: 52)
            })
            
            // 存入按钮
            Button(action: {
                tradeStatus = .deposit
            }, label: {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.down.left")
                    Text("Deposit")
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    AppColor.appColor,
                    in: RoundedRectangle(cornerRadius: 16)
                )
            })
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .background(Color("defaultBackground"))
    }
}

#Preview {
    @Previewable @Namespace var namespace
    
    NavigationView {
        DetailView(
            piggyBankItem: PiggyBankItem(piggyBank: PiggyBank.PiggyBanks[1], statistics: PiggyBankStatistics(), progress: 0),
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
    }
}
