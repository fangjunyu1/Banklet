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
    
    // 当前存钱罐
    var piggyBankItem: PiggyBankItem
    let namespace: Namespace.ID
    // 删除存钱罐闭包
    let onDelete: () -> Void
    
    // 调用评分弹窗
    private func requestAppReview() {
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
                    balanceSection(balance: piggyBankItem.statistics.currentBalance)
                    // 存钱进度
                    progressSection(balance: piggyBankItem.statistics.currentBalance)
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
        
        .sheet(item: $tradeStatus) { status in
            NavigationStack {
                // 存取视图
                TradeView(piggyBankItem: piggyBankItem, status: status) { result in
                    switch result {
                    case .invalidAmount:
                        toast = ToastMessage(message: "Invalid Amount", status: .error)
                        
                    case .insufficientCurrentBalance:
                        
                        toast = ToastMessage(message: "Insufficient Balance", status: .error)
                        
                    case .piggyBankFull:
                        toast = ToastMessage(message: "Piggy Bank Full", status: .success)
                        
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
    private var imageSection: some View {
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
    
    private func balanceSection(balance: Double) -> some View {
        VStack(spacing: 10) {
            Text("Current Balance")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .tracking(1.2)
            
            Text(verbatim: "\(Currency.currencySymbol) \(balance.formattedWithTwoDecimalPlaces())")
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .contentTransition(.numericText(value: balance))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .animation(.easeInOut(duration: 0.5), value: balance)
        }
    }
    
    // MARK: 存钱进度
    @ViewBuilder
    private func progressSection(balance: Double) -> some View {
        if let target = piggyBankItem.piggyBank.effectiveTargetAmount,
           target > 0,
           let progress = piggyBankItem.progress {
            VStack(alignment: .leading, spacing: 18) {
                // 存钱进度
                HStack {
                    Text("Saving Progress")
                        .font(.headline)
                    Spacer()
                    Text(
                        progress.formatted(
                            .percent.precision(.fractionLength(0...1))
                        )
                    )
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(AppColor.appColor)
                }
                
                // 进度条
                ProgressView(value: progress)
                    .tint(AppColor.appColor)
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                    .animation(.easeIn(duration: 1), value: balance)
                
                // 已存入金额 + 目标金额
                HStack {
                    // 已存入金额
                    VStack(alignment: .leading, spacing: 5) {
                        // 已存入
                        Text("Saved")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        // 已存入金额
                        Text(
                            Currency.currencySymbol + " "
                            + piggyBankItem.statistics.currentBalance
                                .formattedWithTwoDecimalPlaces()
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    }
                    Spacer()
                    // 目标金额
                    VStack(alignment: .trailing, spacing: 5) {
                        Text("Target")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(
                            Currency.currencySymbol + " "
                            + target.formattedWithTwoDecimalPlaces()
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    }
                }
                
                Divider()
                
                // 完成日期
                HStack {
                    // 如果完成目标金额，显示“目标已达成”和完成时间
                    if piggyBankItem.progress == 1,
                       let completionDate = piggyBankItem.piggyBank.optionalCompletionDate {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.green)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Goal Achieved")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                Text(
                                    completionDate.formatted(
                                        date: .abbreviated,
                                        time: .omitted
                                    )
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    } else {
                        // 否则，显示距离目标金额
                        Text("Remaining")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(
                            Currency.currencySymbol + " "
                            + (piggyBankItem.piggyBank.remainingAmount ?? 0)
                                .formattedWithTwoDecimalPlaces()
                        )
                        .fontWeight(.semibold)
                    }
                }
                .font(.subheadline)
            }
            .padding(20)
            .background(Color("defaultBackground"))
            .cornerRadius(20)
        }
    }
    
    // MARK: 存钱概览
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 概览
            Text("Overview")
                .font(.headline)
                .padding(.leading, 8)
            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {
                // 创建日期
                overviewItem(
                    title: "Created",
                    value: piggyBankItem.piggyBank.creationDate.formatted(
                        date: .abbreviated, time: .omitted
                    ),
                    icon: "calendar"
                )
                // 存入金额次数
                overviewItem(
                    title: "Deposits",
                    value: "\(piggyBankItem.statistics.depositCount)",
                    icon: "arrow.down.left"
                )
                // 取出金额次数
                overviewItem(
                    title: "Withdrawals",
                    value: "\(piggyBankItem.statistics.withdrawalCount)",
                    icon: "arrow.up.right"
                )
                // 如果有截止日期，显示截止日期
                // 否则，显示存取次数
                if let expirationDate = piggyBankItem.piggyBank.optionalExpirationDate {
                    overviewItem(
                        title: "Deadline",
                        value: expirationDate.formatted(
                            date: .abbreviated, time: .omitted
                        ),
                        icon: "calendar.badge.clock"
                    )
                } else {
                    overviewItem(
                        title: "Transactions",
                        value: "\(piggyBankItem.statistics.recordCount)",
                        icon: "list.bullet.rectangle"
                    )
                }
            }
        }
        .padding(.vertical, 6)
    }
    
    // MARK: - 概况信息单元格
    
    private func overviewItem(
        title: String,
        value: String,
        icon: String
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AppColor.appColor)
                .frame(width: 36, height: 36)
                .background(
                    AppColor.appColor.opacity(0.1),
                    in: RoundedRectangle(cornerRadius: 10)
                )
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(title))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(height: 16)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(height: 16)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("defaultBackground"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - 定期存款
    @ViewBuilder
    private var fixedDepositSection: some View {
        if piggyBankItem.piggyBank.isFixedDeposit,
           let nextDate =  piggyBankItem.piggyBank.nextDepositDate {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Recurring Savings")
                        .font(.headline)
                    Spacer()
                    Image(systemName: "repeat.circle.fill")
                        .foregroundStyle(AppColor.appColor)
                        .font(.title2)
                }
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Deposit Amount")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(piggyBankItem.piggyBank.fixedDepositAmountText)
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 5) {
                        Text("Next Deposit")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(
                            nextDate.formatted(
                                date: .abbreviated, time: .omitted
                            )
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    }
                }
            }
            .padding(20)
            .background(Color("defaultBackground"))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
    
    // MARK: 底部 Bar
    private var bottomBar: some View {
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
