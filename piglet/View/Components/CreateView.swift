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
    // 创建成功后保存的存钱罐
    @State private var createdPiggyBank: PiggyBank?
    // 是否完成
    @State private var isCompleted = false
    // 临时保存的 UIImage 图片
    @State private var selectedImage: UIImage? = nil
    // 吐司提示
    @State private var toast: ToastMessage?
    
    // Sheet
    @State private var isShowIcon = false   // 图标 Sheet
    @State private var activePicker: CreatePickerType?  // 通用 Sheet（定期存款和截止日期）
    @State private var imagePickerType: CreateImagePickerType?
    
    // 焦点
    @FocusState private var isNameFocus: Bool
    @FocusState private var isAmountFocus: Bool
    @FocusState private var isFixedFocus: Bool
    
    // 创建存钱罐
    func createPiggyBank() -> Bool {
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
            nextDepositDate: Date(),
            fixedDepositWeekday: piggyBank.fixedDepositWeekday,
            fixedDepositDay: piggyBank.fixedDepositDay,
            fixedDepositTime: piggyBank.fixedDepositTime,
            customImageFileName: piggyBank.customImageFilename
        )
        // 如果启用了定期存款，计算首次存款时间
        if newPiggyBank.isFixedDeposit {
            guard let nextDate = newPiggyBank.calculateNextDepositDate() else {
                return false
            }
            
            newPiggyBank.nextDepositDate = nextDate
        }
        context.insert(newPiggyBank)
        do {
            try context.save()
            
            // 保存成功后，记录创建的存钱罐
            createdPiggyBank = newPiggyBank
            return true
        } catch {
            print("Fetch failed:", error)
            return false
        }
    }
    
    // 获取用户拍摄/选择图片
    func presentImagePicker(_ type: CreateImagePickerType) {
        // 检查设备是否支持相机
        if type == .camera &&
            !UIImagePickerController.isSourceTypeAvailable(.camera) {
            toast = ToastMessage(
                message: "Camera is unavailable.",
                status: .error
            )
            return
        }
        // 清空当前的 UIImage 图片
        selectedImage = nil
        // 弹出相机/图库 Sheet
        imagePickerType = type
    }
    
    // 获取用户的拍摄/选择的图片并进行抠图
    func removeBackground(from source: UIImage) {
        // 使用 Vision 进行图片主体提取
        do {
            // 标准化原始图片方向
            let normalizedSource = source.normalizedOrientation()
            
            // 使用 Vision 提取前景
            let foreground = try InstanceMask.foregroundInstance(from: normalizedSource)
            
            // 标准化前景图片方向
            let normalizedForeground = foreground.normalizedOrientation()
            
            // 保存到 iCloud
            let newFilename = try ImageManager.saveImage(normalizedForeground)
            
            // 获取旧图片文件名
            let oldFilename = piggyBank.customImageFilename
            
            print("更新前图片文件名:\(piggyBank.customImageFilename ?? "nil")")
            
            // 更新图片文件名
            piggyBank.customImageFilename = newFilename
            
            print("更新后图片文件名:\(piggyBank.customImageFilename ?? "nil")")
            // 删除旧图片
            if let oldFilename, oldFilename != newFilename {
                do {
                    print("检测到旧图片，删除旧图片")
                    try ImageManager.deleteImage(filename: oldFilename)
                } catch {
                    // 旧图片删除失败不影响新图片使用
                    print("旧图片删除失败：\(error)")
                }
            }
            
            print("图片保存成功")
        } catch {
            
            toast = ToastMessage(
                message: "Image cutout failed",
                status: .error
            )
            print("error")
        }
    }
    
    // 清除自定义图片
    func clearCustomImage() {
        
        guard let filename = piggyBank.customImageFilename else {
            return
        }
        
        // 清除图片引用
        piggyBank.customImageFilename = nil
        
        // 删除旧图片
        do {
            try ImageManager.deleteImage(filename: filename)
            print("旧图片删除成功")
        } catch {
            print("旧图片删除失败：\(error)")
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
                        createInfoView
                    }
                }
                .frame(maxWidth: 500)
                
                // 存钱罐按钮
                createButtonView
                
                Color.clear.frame(height: 100)
            }
            .padding(.horizontal,40)
            .padding(.top,30)
        }
        .toast(toast: $toast)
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
            SelectIconView(
                iconName: $piggyBank.icon,
                onSelect: {
                    clearCustomImage()
                    // 关闭 Sheet
                    isShowIcon = false
                },
                onDismiss: {
                    // 仅关闭 Sheet，不修改图片
                    isShowIcon = false
                })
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
        ZStack {
            if let name = piggyBank.customImageFilename {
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
        .frame(maxWidth: 120, maxHeight: 120)
        .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
        .overlay {
            Menu {
                Button("Take Photo") {
                    // 打开相机
                    presentImagePicker(.camera)
                }
                Button("Choose from Photos") {
                    // 打开照片图库
                    presentImagePicker(.photoLibrary)
                }
                
                Button("Choose Icon") {
                    // 打开图标库
                    if !isCompleted {
                        isShowIcon.toggle()
                    }
                }
            } label: {
                Color.clear
            }
        }
        .sheet(
            item: $imagePickerType,
            onDismiss: {
                guard let image = selectedImage else { return }
                removeBackground(from: image)
            }
        ) { type in
            ImagePicker(
                sourceType: type.sourceType,
                selectedImage: $selectedImage
            )
            .ignoresSafeArea()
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
                    .modifier(TitleInfoModifier())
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
                    .submitLabel(.done)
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
                    .modifier(TitleInfoModifier())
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
    
    // MARK: 根据存入类型返回存入时间字符串
    private func ReturnsStoredTimed(
        type: FixedDepositEnum,
        time: Date,
        weekday: Int,
        day: Int
    ) -> String {
        
        // 计算星期名称
        let symbols = Calendar.current.weekdaySymbols
        var weekdayString: String = ""
        if (1...7).contains(weekday) {
            weekdayString = symbols[weekday - 1]
        } else {
            weekdayString = ""
        }
        
        let timeString = switch type {
        case .Daily:
            time.formatted(
                date: .omitted,
                time: .shortened
            )
        case .Weekly:
            weekdayString
        case .Monthly:
            String(localized: "\(day) Day")
        case .Yearly:
            time.formatted(
                date: .abbreviated,
                time: .omitted
            )
        }
        
        return timeString
    }
    
    // 计算定期存款类型返回的 Picker 选项
    private func calculateActivePicker(type: FixedDepositEnum) -> CreatePickerType {
        switch type {
        case .Daily:
                .dailyTime
        case .Weekly:
                .weekly
        case .Monthly:
                .monthly
        case .Yearly:
                .yearly
        }
    }
    // MARK: 定期存款
    private var createRegularView: some View {
        
        return VStack {
            // 开启定期存款
            HStack(spacing: 15) {
                Text("Recurring")
                    .modifier(TitleInfoModifier())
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
                CreateSettingRow(
                    title: "Deposit time",
                    value: LocalizedStringKey(ReturnsStoredTimed(type:  piggyBank.fixedDepositType, time: piggyBank.fixedDepositTime, weekday: piggyBank.fixedDepositWeekday, day: piggyBank.fixedDepositDay))
                ) {
                    // 点击并弹出每天选择 Sheet
                    activePicker = calculateActivePicker(type: piggyBank.fixedDepositType)
                }
                CreateFootNoteView(
                    footNote: .footNote("Set the recurring deposit schedule.")
                )
            }
            
            // 启用定期存款，显示定期存款金额视图
            if piggyBank.isFixedDeposit {
                HStack(spacing: 15) {
                    Text("Per Deposit")
                        .modifier(TitleInfoModifier())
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
                    .modifier(TitleInfoModifier())
                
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
    
    // MARK: 详细信息通用行
    private func infoRow(
        title: LocalizedStringKey,
        value: String
    ) -> some View {
        HStack {
            Text(title)
                .modifier(TitleInfoModifier())
            
            Spacer()
            
            Text(verbatim: value)
                .modifier(FootInfoModifier())
        }
    }
    
    // MARK: 定期存款类型转换方法 -> 返回定期存款类型
    private func recurringTypeName(_ rawValue: String) -> String {
        switch FixedDepositEnum(rawValue: rawValue) {
        case .Daily:
            return String(localized: "Daily")
        case .Weekly:
            return String(localized: "Weekly")
        case .Monthly:
            return String(localized: "Monthly")
        case .Yearly:
            return String(localized: "Yearly")
        case .none:
            return ""
        }
    }
    
    // MARK: 用户创建存钱罐后，显示存钱罐字段
    @ViewBuilder
    private var createInfoView: some View {
        if let piggyBank = createdPiggyBank {
            CreateFootNoteView(footNote: .footNote("Details"))
            VStack(spacing: 14) {
                // 存钱罐名称
                infoRow(title: "Name", value: piggyBank.name)
                
                // 存钱罐目标金额
                if let amount = piggyBank.targetAmountText {
                    Divider()
                        .padding(.horizontal, 10)
                    // 存钱罐目标金额
                    infoRow(title: "Target", value: amount)
                }
                
                // 存钱罐定期存款
                if piggyBank.isFixedDeposit, let type = FixedDepositEnum(rawValue: piggyBank.fixedDepositType) {
                    Divider()
                        .padding(.horizontal, 10)
                    // 定期存款
                    infoRow(
                        title: "Recurring",
                        value: recurringTypeName(piggyBank.fixedDepositType)
                    )
                    
                    Divider()
                        .padding(.horizontal, 10)
                    
                    // 存入时间
                    infoRow(
                        title: "Deposit time",
                        value: ReturnsStoredTimed(type:  type, time: piggyBank.fixedDepositTime, weekday: piggyBank.fixedDepositWeekday, day: piggyBank.fixedDepositDay)
                    )
                    
                    Divider()
                        .padding(.horizontal, 10)
                    
                    // 定期存款金额
                    infoRow(
                        title: "Per Deposit",
                        value: piggyBank.fixedDepositAmountText
                    )
                    
                    Divider()
                        .padding(.horizontal, 10)
                    
                    // 下一次存入时间（触发时间）
                    infoRow(
                        title: "Trigger time",
                        value: piggyBank.nextDepositDate.formatted(
                            date: .abbreviated,
                            time: .omitted
                        )
                    )
                }
                
                // 存钱罐截止日期
                if let expirationDate = piggyBank.optionalExpirationDate {
                    Divider()
                        .padding(.horizontal, 10)
                    // 存钱罐目标金额
                    infoRow(title: "Expiration", value: expirationDate.formatted(
                        date: .abbreviated,
                        time: .omitted
                    ))
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .frame(maxWidth: 400)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .foregroundStyle(Color("defaultBackground"))
                    .cornerRadius(10)
            }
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
                if createPiggyBank() {
                    // 保存并播放完成音效
                    SoundManager.shared.playSound(named: "success")
                    // 标记完成状态
                    isCompleted = true
                } else {
                    print("创建失败")
                }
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
            DatePicker(selection: $piggyBank.fixedDepositTime, displayedComponents: .hourAndMinute) {
                Text(verbatim: "Deposit time")
            }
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
            Picker(selection: $piggyBank.fixedDepositDay, content: {
                ForEach(1...31, id: \.self) { day in
                    Text("\(day) Day")
                        .tag(day)
                }
            }) {
                Text(verbatim: "Deposit day")
            }
            .pickerStyle(.wheel)
            
        case .yearly:
            DatePicker(
                selection: $piggyBank.fixedDepositTime,
                displayedComponents: .date
            ) {
                Text(verbatim: "Deposit date")
            }
            .datePickerStyle(.wheel)
            .labelsHidden()
            
        case .expiration:
            DatePicker(
                selection: Binding(
                    get: {
                        piggyBank.optionalExpirationDate ?? Date()
                    },
                    set: {
                        piggyBank.optionalExpirationDate = $0
                    }
                ),
                displayedComponents: .date
            ) {
                Text(verbatim: "Expiration date")
            }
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
                    .modifier(TitleInfoModifier())
                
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

enum CreateImagePickerType: Identifiable, Equatable {
    case camera
    case photoLibrary
    
    var id: Self { self }
    
    var sourceType: UIImagePickerController.SourceType {
        switch self {
        case .camera:
            return .camera
        case .photoLibrary:
            return .photoLibrary
        }
    }
}

#Preview {
    NavigationStack {
        CreateView()
    }
}
