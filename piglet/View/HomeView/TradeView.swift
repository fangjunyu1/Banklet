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
    @FocusState private var focus: Field?
    
    @State private var amount: Double?
    @State private var remark: String = ""
    @State private var date: Date?
    @State private var tradeStatus: TradeStatus = .prepare
    @State private var context = ModelContainerManager.shared.context
    
    var body: some View {
        ZStack {
            Background()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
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
    
    private var piggyBankButtonView: some View {
        VStack(spacing: 14) {
            Button {
                HapticManager.shared.selectionChanged()
                focus = nil
                
            } label: {
                    Text("Completed")
                        .modifier(ButtonModifier())
            }
            .disabled(
                tradeStatus == .loading ||
                (tradeStatus == .prepare && amount == nil && amount == 0)
            )
            
            if tradeStatus != .finish {
                Button {
                    HapticManager.shared.selectionChanged()
                    focus = nil
                } label: {
                    Text("Cancel")
                        .font(.subheadline)
                        .modifier(GrayTextModifier())
                }
            }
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
