//
//  TradeView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/21.
//

import SwiftUI
import StoreKit

struct TradeView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var idleManager: IdleTimerManager
    @EnvironmentObject var appStorage: AppStorageManager
    // 管理存钱/取钱状态和是否显示TradeView
    @EnvironmentObject var homeVM: HomeViewModel
    @FocusState private var focus: Field?
    
    @State private var amount: Double?
    @State private var remark: String = ""
    @State private var date: Date?
    @State private var tradeStatus: TradeStatus = .prepare
    @State private var context = ModelContainerManager.shared.context
    @State private var tradeTask: Task<Void,Never>?
    
    private var tradeTitle: LocalizedStringKey {
        homeVM.tardeModel == .deposit ? "Deposit" : "Withdraw"
    }
    
    var body: some View {
        ZStack {
            Background()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    if let piggyBank = homeVM.piggyBank {
                        switch tradeStatus {
                        case .prepare:
                            // 存钱信息
                            prepareContent(piggyBank: piggyBank)
                            
                        case .loading:
                            loadingContent
                            
                        case .finish:
                            finishContent
                        }
                    }
                    Spacer()
                    piggyBankButtonView
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 120)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Text("Completed")
                        .modifier(BlackTextModifier())
                }
            }
            
            if appStorage.isDebtModel {
                ToolbarItem(placement: .principal) {
                    Text("Debt Model")
                        .font(.footnote)
                        .fontWeight(.medium)
                        .foregroundColor(Color(hex: "FF7D14"))
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color(hex: "FF7D14").opacity(0.1))
                        .clipShape(Capsule())
                }
            }
            
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                
                Button {
                    focus = nil
                } label: {
                    Text("Completed")
                        .modifier(BlackTextModifier())
                }
            }
        }
        .onAppear {
            focus = .amount
            
            print("显示交易视图，关闭计时器")
            idleManager.isShowingIdleView = true
            idleManager.stopTimer()
        }
        .onDisappear {
            print("关闭交易视图，重启计时器")
            idleManager.isShowingIdleView = false
            idleManager.resetTimer()
        }
    }
    
    @ViewBuilder
    private func prepareContent(piggyBank: PiggyBank) -> some View {
        VStack(spacing: 20) {
            // 存钱罐图标、名称和存入/取出状态
            piggyBankHeaderView(piggyBank: piggyBank)
            // 存钱输入框
            amountInputCard
            
            if appStorage.isAccessNotes {
                noteInputCard
            }
        }
    }
    
    private func piggyBankHeaderView(piggyBank: PiggyBank) -> some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(.gray.opacity(0.16), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                
//                Circle()
//                    .trim(from: 0, to: piggyBank.progress)
//                    .stroke(AppColor.appColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
//                    .rotationEffect(.degrees(-90))
//                    .animation(.easeInOut(duration: 0.3), value: piggyBank.progress)
                
                Image(systemName: piggyBank.icon)
                    .font(.system(size: 30, weight: .medium))
                    .foregroundColor(AppColor.gray)
            }
            .frame(width: 86, height: 86)
            
            Text(LocalizedStringKey(piggyBank.name))
                .font(.headline)
                .foregroundColor(AppColor.gray)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(tradeTitle)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(AppColor.appColor)
                .padding(.vertical, 5)
                .padding(.horizontal, 12)
                .background(AppColor.appColor.opacity(0.12))
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
    }
    
    private var amountInputCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Amount")
                    .font(.footnote)
                    .modifier(GrayTextModifier())
                Spacer()
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(Currency.currencySymbol)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(AppColor.gray)
                    .frame(height: 30)
                
                TextField(value: $amount, format: .number) {
                    Text(verbatim: "0")
                }
                .font(.system(size: 58, weight: .bold))
                .foregroundColor(AppColor.appColor)
                .focused($focus, equals: .amount)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.leading)
                .lineLimit(1)
                .minimumScaleFactor(0.45)
                .frame(minWidth: 120)
                .onChange(of: amount) {
                    HapticManager.shared.selectionChanged()
                }
                .frame(height: 50)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
        }
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .background(Color("defaultBackground"))
        .cornerRadius(24)
    }
    
    private var noteInputCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Notes")
                .font(.footnote)
                .modifier(GrayTextModifier())
            
            TextField(text: $remark) {
                Text("Add notes")
                    .foregroundColor(.gray.opacity(0.5))
            }
            .font(.body)
            .focused($focus, equals: .note)
            .onChange(of: remark) {
                HapticManager.shared.selectionChanged()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("defaultBackground"))
        .cornerRadius(18)
    }
    
    private var loadingContent: some View {
        VStack(spacing: 16) {
            LottieView(
                filename: "FreeBlueLoadingAnimation",
                isPlaying: true,
                playCount: 0,
                isReversed: false,
                tintColor: colorScheme == .light ? nil : .white
            )
            .scaledToFit()
            .scaleEffect(1.3)
            .frame(maxWidth: 100)
            
            Text(homeVM.tardeModel == .deposit ? "Depositing..." : "Withdrawing...")
                .font(.subheadline)
                .modifier(GrayTextModifier())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal, 20)
        .background(Color("defaultBackground"))
        .cornerRadius(24)
    }
    
    private var finishContent: some View {
        VStack(spacing: 22) {
            LottieView(
                filename: "check1",
                isPlaying: true,
                playCount: 1,
                isReversed: false
            )
            .scaledToFit()
            .scaleEffect(1.15)
            .frame(maxWidth: 100)
            
            VStack(spacing: 8) {
                Text("Completed")
                    .font(.headline)
                
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(Currency.currencySymbol)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(AppColor.gray)
                    
                    Text(verbatim: "\(amount?.formatted() ?? "")")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(AppColor.appColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            
            VStack(spacing: 14) {
                resultRow(title: "Time") {
                    Text(date ?? Date(), format: Date.FormatStyle.dateTime)
                        .foregroundColor(AppColor.gray)
                }
                
                if appStorage.isAccessNotes {
                    resultRow(title: "Notes") {
                        if remark.isEmpty {
                            Text("None")
                                .foregroundColor(AppColor.gray)
                                .lineLimit(2)
                        } else {
                            Text(verbatim: remark)
                                .foregroundColor(AppColor.gray)
                                .lineLimit(2)
                        }
                    }
                }
            }
            .font(.subheadline)
        }
        .padding(.vertical, 34)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(Color("defaultBackground"))
        .cornerRadius(24)
    }
    
    private func resultRow<Content: View>(
        title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .modifier(GrayTextModifier())
            
            Spacer()
            
            content()
                .multilineTextAlignment(.trailing)
        }
    }
    
    private var piggyBankButtonView: some View {
        VStack(spacing: 14) {
            Button {
                HapticManager.shared.selectionChanged()
                focus = nil
                
                switch tradeStatus {
                case .prepare:
                    tradeAmount(
                        piggyBank: homeVM.piggyBank,
                        tardeModel: homeVM.tardeModel
                    )
                    
                case .finish:
                    homeVM.isTradeView = false
                    
                    if !appStorage.isRatingWindow {
                        SKStoreReviewController.requestReview()
                        appStorage.isRatingWindow = true
                    } else {
                        print("已经弹出过评分弹窗，不再设置")
                    }
                    
                case .loading:
                    break
                }
            } label: {
                switch tradeStatus {
                case .prepare:
                    Text(tradeTitle)
                        .modifier(ButtonModifier(disableStats: amount == nil))
                    
                case .loading:
                    Text(tradeTitle)
                        .modifier(ButtonModifier())
                    
                case .finish:
                    Text("Completed")
                        .modifier(ButtonModifier())
                }
            }
            .disabled(
                tradeStatus == .loading ||
                (tradeStatus == .prepare && amount == nil && amount == 0)
            )
            
            if tradeStatus != .finish {
                Button {
                    HapticManager.shared.selectionChanged()
                    focus = nil
                    homeVM.isTradeView = false
                    cancelTask()
                } label: {
                    Text("Cancel")
                        .font(.subheadline)
                        .modifier(GrayTextModifier())
                }
            }
        }
    }
    
    func tradeAmount(piggyBank: PiggyBank?,tardeModel: TradeModel) {
        tradeTask?.cancel() // 如果有正在进行的任务，先取消
        
        tradeTask = Task {
            await tradeFlow(piggyBank: piggyBank, tardeModel: tardeModel)
            
        }
    }
    
    func cancelTask() {
        print("取消任务")
        tradeTask?.cancel()
    }
    
    func tradeFlow(piggyBank: PiggyBank?, tardeModel: TradeModel) async {
        guard let piggyBank else {
            print("没有存钱罐")
            return
        }
        guard let amount = amount else {
            print("没有输入任何金额")
            return
        }
        guard amount > 0 else {
            print("输入为0，或小于0，不处理")
            return
        }
        
        // 显示等待动画
        tradeStatus = .loading
        let random = Double.random(in: 2...4)
        print("随机延时:\(random)秒")
        do {
            try await Task.sleep(for: .seconds(random))
        } catch {
            print("任务被取消")
            return
        }
        
        // 计算交易金额
        switch tardeModel {
        case .deposit:
            deposit(piggyBank: piggyBank)
        case .withdraw:
            takeOut(piggyBank: piggyBank)
        }
        
        // 进入完成界面
        self.tradeStatus = .finish
        // 返回成功振动效果
        HapticManager.shared.success()
        // 播放金额音效
        SoundManager.shared.playSound(named: "money1")
    }
    // 存钱逻辑
    func deposit(piggyBank: PiggyBank) {
        // 如果有存入金额
        if let depositAmount = amount {
            // 更新存钱罐的金额，允许超出金额
            print("本次存钱金额:\(depositAmount)，当前金额:\(piggyBank.amount)")
            piggyBank.amount = depositAmount + piggyBank.amount
            // 创建存钱记录
            createRecord(piggyBank: piggyBank, saveMoney: true)
            print("本次存钱后的金额:\(piggyBank.amount)")
        } else {
            print("没有存钱")
        }
    }
    
    // 取钱逻辑
    func takeOut(piggyBank: PiggyBank) {
        // 如果有取款金额
        if let takeOutAmount = amount {
            print("当前金额：\(piggyBank.amount),取出金额:\(takeOutAmount)")
            // 如果开启负债模式，允许存钱罐为负数，否则存钱罐金额最小值为0
            if AppStorageManager.shared.isDebtModel {
                print("当前为负债模式")
                piggyBank.amount = piggyBank.amount - takeOutAmount
                
                // 创建存钱记录
                createRecord(piggyBank: piggyBank, saveMoney: false)
                
                print("取出后的金额:\(piggyBank.amount)")
            } else {
                // 如果不是负债模式
                // 如果当前取出的金额，超出存钱罐金额，显示为0
                if piggyBank.amount - takeOutAmount < 0 {
                    
                    // 创建存钱记录
                    createRecord(piggyBank: piggyBank, saveMoney: false)
                    
                    print("取出金额超过当前金额，当前金额为0")
                    piggyBank.amount = 0
                } else {
                    piggyBank.amount = piggyBank.amount - takeOutAmount
                    // 创建存钱记录
                    createRecord(piggyBank: piggyBank, saveMoney: false)
                    
                    print("取出金额小于当前金额，当前金额:\(piggyBank.amount)")
                }
            }
        } else {
            print("没有取钱")
        }
    }
    
    func createRecord(piggyBank:PiggyBank?,saveMoney: Bool) {
        // 创建存钱记录
        let record = SavingsRecord(amount: amount ?? 0, date: Date(), saveMoney: saveMoney, note: remark.isEmpty ? nil : remark, piggyBank: piggyBank)
            context.insert(record) // 将对象插入到上下文中
        
        // 如果存入金额大于目标金额，标记完成时间
        if let piggyBank = piggyBank,piggyBank.amount > piggyBank.targetAmount {
            piggyBank.completionDate = Date()
        }
        do {
            try context.save() // 提交上下文中的所有更改
        } catch {
            print("保存失败: \(error)")
        }
    }
    
    enum TradeStatus {
        case prepare
        case loading
        case finish
    }
}

enum Field {
    case amount
    case note
}
