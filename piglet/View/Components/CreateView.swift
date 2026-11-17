//
//  CreateView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/19.
//

import SwiftUI

struct CreateView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var context
    // 临时创建存钱罐保存的数据
    @State private var piggyBank = PiggyBankData()
    // 是否完成
    @State private var isCompleted = false
    
    // Sheet
    @State private var isShowIcon = false   // 图标 Sheet
    @State private var activePicker: CreatePickerType?  // 通用 Sheet（定期存款和截止日期）
    
    // 焦点
    @FocusState private var isNameFocus: Bool
    @FocusState private var isAmountFocus: Bool
    @FocusState private var isFixedFocus: Bool
    
    // 创建存钱罐
    func createPiggyBank() {
        // 检查存钱罐未命名的场景
        let name = piggyBank.name.isEmpty ? "PiggyBank" : piggyBank.name
        // 创建存钱罐
        let newPiggyBank = PiggyBank(
            dataVersion: 2,
            name: name,
            icon: piggyBank.icon,
            optionalTargetAmount: piggyBank.optionalTargetAmount,
            optionalExpirationDate: piggyBank.optionalExpirationDate,
            isFixedDeposit: piggyBank.isFixedDeposit,
            fixedDepositType: piggyBank.fixedDepositType,
            fixedDepositAmount: piggyBank.fixedDepositAmount ?? 0,
            nextDepositDate: piggyBank.nextDepositDate,
            fixedDepositWeekday: piggyBank.fixedDepositWeekday,
            fixedDepositDay: piggyBank.fixedDepositDay,
            fixedDepositTime: piggyBank.fixedDepositTime,
        )
        context.insert(newPiggyBank)
        do {
            try context.save()
        } catch {
            print("Fetch failed:", error)
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 创建存钱罐 - 标题
                createTitleView
                
                // 存钱罐图标
                createIconView
                
                // 根据完成状态返回视图
                VStack(spacing: 10) {
                    // 未完成，返回存钱罐输入字段
                    if !isCompleted {
                        // 存钱罐名称
                        createNameView
                        // 存钱罐目标金额
                        createTargetAmountView
                        // 存钱罐定期存款
                        createRegularView
                        // 存钱罐截止日期
                        createExpirationView
                    }  else {
                        // 创建完成，返回存钱罐字段
                        
                    }
                }
                
                // 存钱罐按钮
                createButtonView
                
                Spacer()
            }
            .padding(.horizontal,40)
            .padding(.top,30)
        }
        .navigationTitle("Create")
        .navigationBarTitleDisplayMode(.inline)
        .background {
            Background()
        }
        .onDisappear {
            print("退出视图时，重置信息状态")
            piggyBank = PiggyBankData()
            isCompleted = false
        }
        .sheet(isPresented: $isShowIcon) {
            SelectIconView(iconName: $piggyBank.icon) {
                isShowIcon.toggle()
            }
            .background {
                Background()
            }
        }
        .sheet(item: $activePicker) { picker in
            NavigationStack {
                VStack {
                    Spacer()

                    pickerContent(for: picker)

                    Spacer()
                }
                .navigationTitle("Select")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Completed") {
                            activePicker = nil
                        }
                    }
                }
            }
            .presentationDetents([.height(320)])
            .presentationDragIndicator(.visible)
        }
        .toolbar {
            if isAmountFocus || isFixedFocus {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    
                    Button("Completed") {
                        isAmountFocus = false
                        isFixedFocus = false
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 100)
        }
    }
    
    // MARK: 创建存钱罐 - 标题和副标题
    private var createTitleView: some View {
        HStack {
            VStack(alignment: .leading,spacing: 10) {
                Text(isCompleted ? "Creation completed" : "Create Piggy")
                    .font(.title2)
                    .fontWeight(.medium)
                Text(isCompleted ? "Your piggy bank has been created. You can now start adding savings and tracking your goal progress." : "Please fill in your savings plan information completely, and set the name, goal and starting amount step by step.")
                    .font(.footnote)
                    .foregroundColor(AppColor.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: 存钱罐图标视图
    private var createIconView: some View {
        // 存钱罐贴纸
        OutlinedImageView(
            name: piggyBank.getImg
        )
        .frame(maxWidth: 120)
        .frame(maxHeight: 120)
        .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
        .onTapGesture {
            if !isCompleted {
                isShowIcon.toggle()
            }
        }
    }
    
    // MARK: 存钱罐名称视图
    private var createNameView: some View {
        var remainCharacters: Int {
            30 - piggyBank.name.count
        }
        
        return VStack {
            HStack(spacing: 15) {
                Text("Name")
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 60, alignment: .leading)
                TextField("Set the name of the piggy bank", text: $piggyBank.name)
                    .frame(height: 22)
                    .font(.subheadline)
                    .focused($isNameFocus)
                    .minimumScaleFactor(0.5)
                    .onChange(of: piggyBank.name) {
                        if piggyBank.name.count > 30 {
                            piggyBank.name = String(piggyBank.name.prefix(30))
                        }
                    }
            }
            .modifier(CreateInputModifier())
            .transition(.move(edge: .top).combined(with: .opacity))
            
            CreateFootNoteView(footNote: .view(AnyView(
                HStack(spacing: 3) {
                    Text("Remaining")
                    Text(verbatim: "\(remainCharacters)")
                    Text("Characters.")
                }
            )))
        }
    }
    
    // MARK: 存钱罐金额视图
    private var createTargetAmountView: some View {
        VStack {
            HStack(spacing: 15) {
                Text("Target")
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 60, alignment: .leading)
                TextField(value: $piggyBank.optionalTargetAmount, format: .number) {
                    Text(verbatim: "0")
                }
                .frame(height: 22)
                .font(.subheadline)
                .focused($isAmountFocus)
                .keyboardType(.decimalPad)   // 数字 + 小数点键盘
            }
            .modifier(CreateInputModifier())
            .transition(.move(edge: .top).combined(with: .opacity))
            
            CreateFootNoteView(footNote: .footNote("Set a target amount for your piggy bank."))
        }
    }
    
    // MARK: 定期存款
    private var createRegularView: some View {
        
        // 计算星期名称
        func weekdayName(_ weekday: Int) -> String {
            let symbols = Calendar.current.weekdaySymbols

            guard (1...7).contains(weekday) else {
                return ""
            }

            return symbols[weekday - 1]
        }
        
        return VStack {
            // 开启定期存款
            HStack(spacing: 15) {
                Text("Recurring")
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 60, alignment: .leading)
                Spacer()
                Toggle(isOn: $piggyBank.isFixedDeposit.animation(.bouncy)) {
                    Text(verbatim: "")
                }
                .frame(width: 100,height: 22)
            }
            .modifier(CreateInputModifier())
            .transition(.move(edge: .top).combined(with: .opacity))
            
            CreateFootNoteView(footNote: .footNote("Set up a fixed deposit for your piggy bank."))
            
            if piggyBank.isFixedDeposit {
                
                // 定期存款类型
                Picker(
                    selection: $piggyBank.fixedDepositType,
                    content: {
                        ForEach(FixedDepositEnum.allCases) { option in
                            Text(LocalizedStringKey(option.rawValue)).tag(option)
                        }
                    }, label: {
                        Text(verbatim: "")
                    }
                )
                .labelsHidden()
                .pickerStyle(.segmented)
                .padding(.vertical, 5)
                
                // 根据定期类型显示对应位置
                switch piggyBank.fixedDepositType {
                    
                case .Daily:
                    CreateSettingRow(
                        title: "Deposit time",
                        value: LocalizedStringKey(piggyBank.fixedDepositTime.formatted(
                            date: .omitted,
                            time: .shortened
                        ))
                    ) {
                        // 点击并弹出每天选择 Sheet
                        activePicker = .dailyTime
                    }
                case .Weekly:
                    CreateSettingRow(
                        title: "Deposit time",
                        value: LocalizedStringKey(weekdayName(piggyBank.fixedDepositWeekday))
                    ) {
                        // 点击并弹出每周选择 Sheet
                        activePicker = .weekly
                    }
                case .Monthly:
                    CreateSettingRow(
                        title: "Deposit time",
                        value: "\(piggyBank.fixedDepositDay) Day"
                    ) {
                        // 点击并弹出每周选择 Sheet
                        activePicker = .monthly
                    }
                case .Yearly:
                    CreateSettingRow(
                        title: "Deposit time",
                        value: LocalizedStringKey(piggyBank.fixedDepositTime.formatted(
                            date: .abbreviated,
                            time: .omitted))
                    ) {
                        // 点击并弹出每周选择 Sheet
                        activePicker = .yearly
                    }
                }
                
                CreateFootNoteView(
                    footNote: .footNote("Set the recurring deposit schedule.")
                )
            }
            
            // 启用定期存款，显示定期存款金额视图
            if piggyBank.isFixedDeposit {
                HStack(spacing: 15) {
                    Text("Per Deposit")
                        .font(.subheadline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(width: 60, alignment: .leading)
                    TextField(value: $piggyBank.fixedDepositAmount, format: .number) {
                        Text(verbatim: "0")
                    }
                    .frame(height: 22)
                    .font(.subheadline)
                    .focused($isFixedFocus)
                    .keyboardType(.decimalPad)   // 数字 + 小数点键盘
                }
                .modifier(CreateInputModifier())
                .transition(.move(edge: .top).combined(with: .opacity))
                
                CreateFootNoteView(footNote: .footNote("Set a fixed deposit amount for the piggy bank."))
            }
        }
    }
    
    // MARK: 截止日期视图
    private var createExpirationView: some View {
        VStack {
            HStack(spacing: 10) {
                Text("Expiration date")
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 60, alignment: .leading)
                
                Spacer()
                
                // 开启截止日期按钮
                Toggle(isOn: Binding(get: {
                    piggyBank.optionalExpirationDate != nil
                }, set: { value in
                    if value {
                        piggyBank.optionalExpirationDate = Calendar.current.date(
                            byAdding: .day,
                            value: 1,
                            to: Date()
                        )
                    } else {
                        piggyBank.optionalExpirationDate = nil
                    }
                }).animation(.bouncy)) {
                    Text(verbatim: "")
                }
                .frame(width: 60,height: 22)
                .offset(x: -5)
            }
            .modifier(CreateInputModifier())
            .transition(.move(edge: .top).combined(with: .opacity))
            
            
            // 如果开启截止日期，显示截止日期字段
            if let date = piggyBank.optionalExpirationDate {
                CreateSettingRow(
                    title: "Expiration",
                    value: LocalizedStringKey(date.formatted(
                        date: .abbreviated,
                        time: .omitted))
                ) {
                    // 点击并弹出每周选择 Sheet
                    activePicker = .expiration
                }
            }
            
            CreateFootNoteView(footNote: .footNote("Set an expiration date for the piggy bank."))
        }
    }
    
    // MARK: 完成按钮
    private var createButtonView: some View {
        Button(action: {
            // 振动
            HapticManager.shared.selectionChanged()
            // 如果是最后一个 tab
            if isCompleted {
                // 关闭创建存钱罐视图
                dismiss()
            } else {
                // 创建存钱罐
                createPiggyBank()
                // 保存并播放完成音效
                SoundManager.shared.playSound(named: "success")
                // 标记完成状态
                isCompleted.toggle()
            }
        }, label: {
            Text(isCompleted ? "Completed" :  "Continue")
                .modifier(ButtonModifier())
        })
    }
    
    // MARK: 选择 Sheet 内容
    @ViewBuilder
    private func pickerContent(for picker: CreatePickerType) -> some View {
        switch picker {

        case .dailyTime:
            DatePicker(
                "Deposit time",
                selection: $piggyBank.fixedDepositTime,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()

        case .weekly:
            HStack(spacing: 0) {
                ForEach(1...7, id: \.self) { weekday in
                    Button {
                        piggyBank.fixedDepositWeekday = weekday
                    } label: {
                        Text(
                            Calendar.current.veryShortStandaloneWeekdaySymbols[
                                weekday - 1
                            ]
                        )
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            weekday == piggyBank.fixedDepositWeekday
                            ? .blue : .secondary
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background {
                            if weekday == piggyBank.fixedDepositWeekday {
                                Circle()
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(width: 40, height: 40)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)

        case .monthly:
            Picker(
                "Deposit day",
                selection: $piggyBank.fixedDepositDay
            ) {
                ForEach(1...31, id: \.self) { day in
                    Text("\(day) Day")
                        .tag(day)
                }
            }
            .pickerStyle(.wheel)

        case .yearly:
            DatePicker(
                "Deposit date",
                selection: $piggyBank.fixedDepositTime,
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()

        case .expiration:
            DatePicker(
                "Expiration date",
                selection: Binding(
                    get: {
                        piggyBank.optionalExpirationDate ?? Date()
                    },
                    set: {
                        piggyBank.optionalExpirationDate = $0
                    }
                ),
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
        }
    }
}

// 输入框样式
struct CreateInputModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(height: 22)
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .frame(maxWidth: 400)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppColor.gray.opacity(0.2), lineWidth: 8)
                    .background(Color("defaultBackground"))
                    .cornerRadius(10)
            }
    }
}

// 底部注释文字
struct CreateFootNoteView: View{
    var footNote: FootNoteType
    
    var body: some View {
        HStack {
            switch footNote {
            case .footNote(let localizedStringKey):
                Text(localizedStringKey)
            case .view(let view):
                view
            }
            Spacer()
        }
        .font(.caption2)
        .foregroundColor(Color.gray)
        .fixedSize(horizontal: false, vertical: true)
        .offset(x: 10)
    }
}

// 统一处理标题、当前值和点击事件
struct CreateSettingRow: View {
    let title: LocalizedStringKey
    let value: LocalizedStringKey
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Text(title)
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 60, alignment: .leading)
                
                Spacer()
                
                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.5)
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .modifier(CreateInputModifier())
    }
}

enum FootNoteType {
    case footNote(LocalizedStringKey)
    case view(AnyView)
}

enum CreatePickerType: Identifiable {
    case dailyTime
    case weekly
    case monthly
    case yearly
    case expiration
    
    var id: Self { self }
}

#Preview {
    NavigationStack {
        CreateView()
    }
}
