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
    @Environment(\.modelContext) var context
    @Environment(AppStorageManager.self) var appStorage
    
    // 管理存钱/取钱状态和是否显示TradeView
    @FocusState private var focus: Field?
    
    // 传入存钱罐对象
    var piggyBank: PiggyBank
    // 存取状态
    var status: TradeType
    
    @State private var amount: Double?
    @State private var note: String = ""
    
    // 按钮命令
    func buttonAction() {
        // 振动效果
        HapticManager.shared.selectionChanged()
        // 取消聚焦
        focus = nil
        // 执行存钱/取钱代码
        if let amount {
            switch status {
            case .deposit:
                piggyBank.deposit(amount: amount, context: context, note: note)
            case .withdraw:
                piggyBank.withdraw(amount: amount, context: context, note: note)
            }
        }
        
        print("当前存钱罐金额:\(piggyBank.currentBalance)")
        print("当前目标金额:\(piggyBank.optionalTargetAmount)")
        print("当前存钱罐进度:\(piggyBank.progressText)")
        
        // 退出当前视图
        dismiss()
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
//                .padding(.top, 20)
//                .padding(.bottom, 120)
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
    
    // 输入视图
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
        .environment(ModelConfigManager.shared)    // 加载 iCloud 配置环境
        .environment(IdleTimerManager.shared)
        .modelContainer(ModelContainerManager.shared.container)   // 加载 iCloud 容器环境
    }
}
