//
//  CreateView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/19.
//

import SwiftUI

// 创建视图输入框
enum CreateField {
    case name
    case amount
    case fixed
}

struct CreateView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var context
    
    // 创建存钱罐
    @State private var piggyBank = PiggyBank()
    // 存钱罐状态
    @State private var status: CreateStatus = CreateStatus.create
    // 临时保存的 UIImage 图片
    @State private var selectedImage: UIImage?
    // 吐司提示
    @State private var toast: ToastMessage?
    
    // Sheet
    @State private var isShowIcon = false   // 图标 Sheet
    @State private var activePicker: CreatePickerType?  // 通用 Sheet（定期存款和截止日期）
    @State private var imagePickerType: CreateImagePickerType?
    
    // 焦点
    @FocusState private var focusedField: CreateField?
    
    // 创建存钱罐
    func createPiggyBank() {
        // 检验存钱罐数据
        guard validatePiggyBank() else {
            return
        }
        
        // 将存钱罐插入到当前上下文中
        context.insert(piggyBank)
        do {
            // 尝试保存存钱罐
            try context.save()
            // 保存成功，播放完成音效
            SoundManager.shared.playSound(named: "success")
            // 标记完成状态
            status = .successful
        } catch {
            print("Save failed:", error)
            // 从当前上下文中删除存钱罐
            context.delete(piggyBank)
            // 标记失败状态
            status = .failed
        }
    }
    
    // 验证存钱罐
    private func validatePiggyBank() -> Bool {
        // 检查存钱罐名称
        let name = piggyBank.name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard !name.isEmpty else {
            toast = ToastMessage(
                message: "Please enter a piggy bank name.",
                status: .error
            )
            return false
        }
        
        // 检查定期存款
        if piggyBank.isFixedDeposit {
            // 如果存钱罐的定期存款金额小于 0
            guard piggyBank.fixedDepositAmount > 0 else {
                toast = ToastMessage(
                    message: "Enter a valid amount per deposit.",
                    status: .error
                )
                return false
            }
            
            // 计算存钱罐的下一次定期存款时间
            guard let nextDate = piggyBank.calculateNextDepositDate() else {
                toast = ToastMessage(
                    message: "Unable to calculate the next deposit date.",
                    status: .error
                )
                return false
            }
            piggyBank.nextDepositDate = nextDate
        }
        
        return true
    }
    
    // 获取用户拍摄/选择图片
    func presentImagePicker(_ type: CreateImagePickerType) {
        // 检查设备是否支持相机
        // 如果当前类型为相机，并且相机不可用，返回相机不可用提示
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
        Task {
            // 使用 Vision 进行图片主体提取
            do {
                // MARK: 处理图片方向、提取前景图片并保存到 iCloud，返回 iCloud 文件名称
                // 标准化原始图片方向
                let normalizedSource = source.normalizedOrientation()
                // 在后台线程中，使用 Vision 提取前景
                let foreground = try await Task.detached {
                    try InstanceMask.foregroundInstance(from: normalizedSource)
                }.value
                // 标准化前景图片方向
                let normalizedForeground = foreground.normalizedOrientation()
                // 保存到 iCloud
                let newFilename = try ImageManager.saveImage(normalizedForeground)
                
                // MARK: 更新存钱罐中的自定义图标名称
                // 获取旧图片文件名
                let oldFilename = piggyBank.customImageFileName
                // 更新图片文件名
                piggyBank.customImageFileName = newFilename
                
                // MARK: 尝试删除旧图片
                if let oldFilename, oldFilename != newFilename {
                    // 尝试删除旧图片
                    try? ImageManager.deleteImage(filename: oldFilename)
                }
            } catch {
                toast = ToastMessage(
                    message: "Image cutout failed",
                    status: .error
                )
            }
        }
    }
    
    // 清除自定义图片
    func clearCustomImage() {
        
        guard let filename = piggyBank.customImageFileName else {
            return
        }
        
        // 清除图片引用
        piggyBank.customImageFileName = nil
        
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
                
                // 根据状态返回视图
                VStack(spacing: 10) {
                    // 未完成，返回存钱罐输入字段
                    if status == .create {
                        VStack {
                            // 存钱罐名称
                            createNameView
                            // 存钱罐目标金额
                            createTargetAmountView
                            // 存钱罐定期存款
                            createRegularView
                            // 存钱罐截止日期
                            createExpirationView
                        }
                    } else if status == .successful {
                        createInfoView
                    }
                }
                .frame(maxWidth: 500)
                
                // 存钱罐按钮
                createButtonView
            }
            .padding(.horizontal,40)
            .padding(.top,30)
        }
        .toast(toast: $toast)
        .navigationTitle("Create")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Spacer().frame(height: 50)
        }
        .background {
            Background()
        }
        .onDisappear {
            // 如果没有成功创建存钱罐，清理临时上传的图片
            if status != .successful {
                clearCustomImage()
            }
            
            // 清理临时图片
            selectedImage = nil
        }
        .onChange(of: piggyBank) {
            print("piggyBank 状态发生变化")
            print("当前对象：", ObjectIdentifier(piggyBank))
        }
        
        // 弹出系统提供的图标库
        .sheet(isPresented: $isShowIcon) {
            SelectIconView(
                iconName: $piggyBank.icon,
                onSelect: {
                    // 如果用户选择系统提供的图标，清理用户上传的自定义图标
                    clearCustomImage()
                    // 关闭 Sheet
                    isShowIcon = false
                },
                onDismiss: {
                    // 仅关闭 Sheet
                    isShowIcon = false
                })
            .background {
                Background()
            }
        }
        
        // 选择定期存款时间或者截止日期时，弹出 Picker 视图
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
                    // 如果 Sheet 为截止时间，显示清理截止时间的清理按钮
                    if activePicker == .expiration {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Clear", role: .destructive) {
                                // 清理存钱罐的截止日期
                                piggyBank.optionalExpirationDate = nil
                                activePicker = nil
                            }
                        }
                    }
                    // 完成按钮
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            // 如果当前为截止时间，存钱罐的截止时间为空
                            // 默认使用当前时间延后一年时间，作为存钱罐的截止时间
                            if activePicker == .expiration,
                               piggyBank.optionalExpirationDate == nil {
                                let calendar = Calendar.current
                                let now = Date()
                                
                                let in1Year = calendar.date(
                                    byAdding: .year,
                                    value: 1,
                                    to: now
                                )
                                
                                piggyBank.optionalExpirationDate = in1Year
                            }
                            activePicker = nil
                        }
                    }
                }
            }
            .presentationDetents([.height(320)])
            .presentationDragIndicator(.visible)
        }
        .toolbar {
            // 如果输入金额或者定期存款金额聚焦时，弹出“完成”按钮
            // 点击按钮可以取消聚焦
            if focusedField == .amount || focusedField == .fixed {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    
                    Button("Completed") {
                        focusedField = nil
                    }
                }
            }
        }
    }
    
    // MARK: 创建存钱罐 - 标题和副标题
    private var createTitleView: some View {
        HStack {
            VStack(alignment: .leading,spacing: 10) {
                Group {
                    switch status {
                    case .create:
                        Text("Create Piggy")
                    case .successful:
                        Text("Creation completed")
                    case .failed:
                        Text("Creation failed")
                    }
                }
                .font(.title2)
                .fontWeight(.medium)
                
                Group {
                    switch status {
                    case .create:
                        Text("Please fill in your savings plan information completely, and set the name, goal and starting amount step by step.")
                    case .successful:
                        Text("Your piggy bank has been created. You can now start adding savings and tracking your goal progress.")
                    case .failed:
                        Text("Something went wrong while creating your piggy bank. Please try again.")
                    }
                }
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
        piggyBank.iconImageView
            .frame(maxWidth: 120, maxHeight: 120)
            .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
            .overlay {
                if status == .create {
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
                            // 创建阶段，可以点击图标并打开图标库
                            if status == .create {
                                isShowIcon.toggle()
                            }
                        }
                    } label: {
                        Color.clear
                    }
                }
            }
            .sheet(
                item: $imagePickerType,
                onDismiss: {
                    // 如果没有选择/拍摄图片，则退出
                    guard let image = selectedImage else { return }
                    // 如果选择/拍摄图片，移除图片背景，并将图片名称更新到存钱罐中
                    removeBackground(from: image)
                }
            ) { type in
                // 相机/相册选择视图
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
                    .focused($focusedField, equals: .name)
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
                    Text("Optional")
                }
                .frame(height: 22)
                .font(.subheadline)
                .focused($focusedField, equals: .amount)
                .keyboardType(.decimalPad)   // 数字 + 小数点键盘
            }
            .modifier(CreateInputModifier())
            .transition(.move(edge: .top).combined(with: .opacity))
            
            CreateFootNoteView(footNote: .footNote("Leave empty if you don't have a savings target."))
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
            
            CreateFootNoteView(footNote: .footNote("Set up recurring deposits for your piggy bank."))
            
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
                    value: LocalizedStringKey(ReturnsStoredTimed(type:  FixedDepositEnum(rawValue: piggyBank.fixedDepositType) ?? FixedDepositEnum.Daily, time: piggyBank.fixedDepositTime, weekday: piggyBank.fixedDepositWeekday, day: piggyBank.fixedDepositDay))
                ) {
                    // 点击并弹出每天选择 Sheet
                    activePicker = calculateActivePicker(type: FixedDepositEnum(rawValue: piggyBank.fixedDepositType) ?? FixedDepositEnum.Daily)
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
                    .focused($focusedField, equals: .fixed)
                    .keyboardType(.decimalPad)   // 数字 + 小数点键盘
                }
                .modifier(CreateInputModifier())
                .transition(.move(edge: .top).combined(with: .opacity))
                
                CreateFootNoteView(footNote: .footNote("Set the amount for each deposit."))
            }
        }
    }
    
    // MARK: 截止日期视图
    private var createExpirationView: some View {
        VStack {
            // 如果开启截止日期，显示截止日期字段
            CreateSettingRow(
                title: "Expiration",
                value: LocalizedStringKey(
                    piggyBank.optionalExpirationDate?.formatted(
                        date: .abbreviated,
                        time: .omitted
                    ) ?? "Year / Month / Day")
            ) {
                // 点击并弹出每周选择 Sheet
                activePicker = .expiration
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
    
    // MARK: 创建成功，显示存钱罐字段
    @ViewBuilder
    private var createInfoView: some View {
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
    
    // MARK: 完成按钮
    private var createButtonView: some View {
        
        let statusString: String = switch status {
        case .create:
            "Continue"
        case .successful:
            "Completed"
        case .failed:
            "Quit"
        }
        
        return Button(action: {
            // 振动
            HapticManager.shared.selectionChanged()
            
            switch status {
            case .create:
                // 调用创建存钱罐
                createPiggyBank()
            case .successful, .failed:
                // 关闭创建存钱罐视图
                dismiss()
            }
        }, label: {
            Text(LocalizedStringKey(statusString))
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
            
            // 截止日期
        case .expiration:
            let calendar = Calendar.current
            let now = Date()
            
            let in1Year = calendar.date(
                byAdding: .year,
                value: 1,
                to: now
            )
            
            DatePicker(
                selection: Binding(
                    get: {
                        piggyBank.optionalExpirationDate ?? in1Year!
                    },
                    set: {
                        piggyBank.optionalExpirationDate = $0
                    }
                ),
                displayedComponents: .date
            ) {
                Text(verbatim: "Expiration")
            }
            .datePickerStyle(.wheel)
            .labelsHidden()
        }
    }
}


enum CreateStatus {
    case create
    case successful
    case failed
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
            .modelContainer(PiggyBank.preview)
            .environment(SoundManager.shared)
            .environment(AppStorageManager.shared)
            .environment(IAPManager.shared)
            .environment(ModelConfigManager.shared)    // 加载 iCloud 配置环境
            .environment(IdleTimerManager.shared)
    }
}
