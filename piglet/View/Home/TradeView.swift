//
//  TradeView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/21.
//

import SwiftUI
import StoreKit
import SwiftData

struct TradeView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) var context
    @Environment(AppStorageManager.self) var appStorage
    
    // 管理存钱/取钱状态和是否显示TradeView
    @FocusState private var focus: Field?
    
    // 传入存钱罐对象
    var piggyBankItem: PiggyBankItem
    // 存取状态
    var status: TradeType
    
    // 操作完成回调
    var onCompletion: ((AccessStatus) -> Void)?
    
    @State private var amount: Double?
    @State private var note: String = ""
    
    // 按钮命令
    func buttonAction() {
        // 振动效果
        HapticManager.shared.selectionChanged()
        // 取消聚焦
        focus = nil
        
        guard let amount else {
            return
        }
        
        // 执行存钱/取钱代码
        let result: AccessStatus
        
        switch status {
        case .deposit:
            result = piggyBankItem.piggyBank.deposit(amount: amount, context: context, note: note)
        case .withdraw:
            result = piggyBankItem.piggyBank.withdraw(amount: amount, context: context, note: note)
        }
        
        // 退出当前视图
        dismiss()
        
        // 将执行结果返回上一层
        onCompletion?(result)
    }
    
    var recommendedAmount: [Double] {
        let defaultAmount = [50.0, 100.0, 500.0, 1000.0]

        guard let target = piggyBankItem.piggyBank.effectiveTargetAmount else {
            return defaultAmount
        }

        switch target {
        case ..<100:
            return [10.0, 20.0, 30.0, 50.0]

        case ..<500:
            return [10.0, 20.0, 50.0, 100.0]

        case ..<1000:
            return [20.0, 50.0, 100.0, 300.0]

        case ..<3000:
            return [50.0, 100.0, 200.0, 500.0]

        case ..<10000:
            return [50.0, 100.0, 500.0, 1000.0]

        default:
            return [100.0, 500.0, 1000.0, 2000.0]
        }
    }
    
    var body: some View {
        ZStack {
            // 背景颜色
            Background()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    // 存钱输入框
                    amountInputCard
                    
                    // 备注视图
                    if appStorage.isAccessNotes {
                        noteInputCard
                    }
                    
                    // 按钮视图
                    ButtonView
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationTitle(navigationTitleText)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // 完成按钮
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    dismiss()
                } label: {
                    Text("Completed")
                        .modifier(BlackTextModifier())
                }
            }
            
            // 输入框的完成按钮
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
        }
    }
    
    var numWidth: CGFloat {
        let spacing = 33.0
        let minWidth = max(
            spacing,
            CGFloat(amount?.formatted( .number.grouping(.never)).count ?? 0) * spacing)
        let maxWidth = min(minWidth, 250)
        print("maxWidth: \(maxWidth)")
        return maxWidth
    }
    
    // 输入视图
    private var amountInputCard: some View {
        VStack(alignment: .center, spacing: 14) {
            // 图标和名称
            HStack {
                piggyBankItem.piggyBank.normalIconImageView
                    .frame(height: 16)
                Text(piggyBankItem.piggyBank.name)
                    .font(.footnote)
                    .modifier(GrayTextModifier())
            }
            .padding(10)
            .background(AppColor.lightGray)
            .cornerRadius(10)
            
            // 输入金额
            HStack {
                Text(Currency.currencySymbol)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(AppColor.gray)
                TextField(value: $amount, format: .number.grouping(.never)) {
                    Text(verbatim: "0")
                }
                .font(.system(size: 50))
                .fontWeight(.bold)
                .focused($focus, equals: .amount)
                .foregroundColor(AppColor.appColor)
                .keyboardType(.decimalPad)
                .frame(width: numWidth, height: 60)
                .onChange(of: amount) {
                    HapticManager.shared.selectionChanged()
                }
            }
            .frame(height: 60)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            
            // 当前余额
            HStack {
                Text("Current Balance")
                HStack(spacing: 0) {
                    Text(verbatim: "\(Currency.currencySymbol)")
                    Text(verbatim: "\(piggyBankItem.statistics.currentBalance.formattedWithTwoDecimalPlaces())")
                }
                if status == .withdraw
                    && piggyBankItem.statistics.currentBalance > 0 {
                    Text("Withdraw All")
                        .fontWeight(.medium)
                        .foregroundStyle(AppColor.appColor)
                        .onTapGesture {
                            amount = piggyBankItem.statistics.currentBalance
                        }
                        .padding(.leading, 3)
                }
            }
            .font(.footnote)
            .foregroundStyle(AppColor.gray)
            
            // 存取固定金额列表
            HStack(spacing: 10) {
                ForEach(recommendedAmount, id:\.self) { num in
                    Button(action: {
                        amount = num
                    }, label: {
                        Text(verbatim: "\(Int(num))")
                            .font(.footnote)
                            .fontWeight(.medium)
                            .frame(width: 60, height: 30)
                            .foregroundStyle(AppColor.inverseBackground)
                            .background(AppColor.lightGray.opacity(0.5))
                            .cornerRadius(10)
                    })
                }
            }
        }
        .padding(20)
        .background(Color("defaultBackground"))
        .cornerRadius(24)
    }
    
    // MARK: 备注视图
    private var noteInputCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField(text: $note) {
                Text("Add Note (Optional)")
                    .foregroundColor(.gray.opacity(0.5))
            }
            .focused($focus, equals: .note)
            .onChange(of: note) {
                // 输入备注时，触发震动效果
                HapticManager.shared.selectionChanged()
            }
        }
        .padding(16)
        .background(Color("defaultBackground"))
        .cornerRadius(18)
    }
    
    // MARK: 确认按钮
    private var ButtonView: some View {
        VStack(spacing: 14) {
            Button {
                buttonAction()
            } label: {
                Text(status == .deposit ? "Confirm Deposit" : "Confirm Withdrawal")
                    .modifier(ButtonModifier(disableStats: amount == nil || amount == 0))
            }
        }
    }
    
    enum TradeStatus {
        case prepare
        case loading
        case finish
    }
}

// MARK: TradeView 计算属性
extension TradeView {
    var navigationTitleText: LocalizedStringKey {
        switch status {
        case .deposit:
            "Deposit"
        case .withdraw:
            "Withdraw"
        }
    }
}

enum Field {
    case amount
    case note
}

struct PreviewTradeView: View {
    @Query var piggyBanks: [PiggyBank]
    
    var body: some View {
        VStack {
            if let piggyBank = piggyBanks.first {
                TradeView(
                    piggyBankItem: PiggyBankItem(
                        piggyBank: piggyBank,
                        statistics: PiggyBankStatistics(),
                        progress: nil
                    ),
                    status: .withdraw,
                )
            } else {
                ContentUnavailableView(
                    "No piggy bank?",
                    systemImage: "tray"
                )
            }
        }
    }
}

#Preview {
    NavigationView {
        PreviewTradeView()
    }
    .modelContainer(PiggyBank.preview)
    .environment(SoundManager.shared)
    .environment(AppStorageManager.shared)
    .environment(IAPManager.shared)
    .environment(ModelConfigManager.shared)
    .environment(IdleTimerManager.shared)
}
