//
//  DetailView.swift
//  piglet
//
//  Created by 方君宇 on 2026/10/29.
//

import SwiftUI
import SwiftData

// 交易类型
enum TradeType: Int, Identifiable {
    var id: Int {
        self.rawValue
    }
    case deposit
    case withdraw
}

//struct DetailView: View {
//    @Environment(\.colorScheme) var colorScheme
//    @Environment(\.dismiss) var dismiss
//    
//    @State private var tradeStatus:TradeType? = nil
//    @State private var toast: ToastMessage?
//    
//    // 当前存钱罐
//    var piggyBank: PiggyBank
//    let namespace: Namespace.ID
//    // 删除存钱罐闭包
//    let onDelete: () -> Void
//    
//    var body: some View {
//        // 存钱罐内容
//        ZStack {
//            // 存钱罐信息
//            ScrollView(showsIndicators: false) {
//                VStack {
//                    // 图片区域
//                    imageSection
//                    // 当前余额
//                    balanceSection
//                    // 存钱进度
//                    progressSection
//                    // 存钱概览
//                    statisticsSection
//                }
//            }
//            
//            // 底部 TabView
//            VStack {
//                Spacer()
//                HStack {
//                    HStack {
//                        NavigationLink(destination: {
//                            AccessTimesView(piggyBank: piggyBank)
//                        }, label: {
//                            HStack {
//                                Image(systemName: "list.dash")
//                                    .imageScale(.medium)
//                            }
//                            .font(.headline)
//                            .fontWeight(.medium)
//                            .foregroundStyle(AppColor.darkGray)
//                            .frame(width: 40, height: 30)
//                        })
//                        
//                        Divider()
//                            .frame(height: 20)
//                        
//                        
//                        // 取出按钮
//                        Button(action: {
//                            tradeStatus = .withdraw
//                        }, label: {
//                            HStack {
//                                Image(systemName: "arrow.up.right")
//                                    .imageScale(.medium)
//                            }
//                            .font(.headline)
//                            .fontWeight(.medium)
//                            .foregroundStyle(AppColor.darkGray)
//                            .frame(width: 40, height: 30)
//                        })
//                    }
//                    .padding(.vertical, 10)
//                    .padding(.horizontal, 10)
//                    .background {
//                        RoundedRectangle(cornerRadius: 20)
//                            .foregroundStyle(Color("defaultBackground"))
//                            .shadow(radius: 1)
//                    }
//                    Spacer()
//                    
//                    // 存入按钮
//                    Button(action: {
//                        tradeStatus = .deposit
//                    }, label: {
//                        HStack(spacing: 10) {
//                            Image(systemName: "arrow.down.left")
//                            Text("Deposit")
//                        }
//                        .font(.headline)
//                        .fontWeight(.medium)
//                        .padding(.vertical, 16)
//                        .frame(width: 200)
//                        .foregroundStyle(Color.white)
//                        .background(AppColor.appColor)
//                        .cornerRadius(16)
//                    })
//                }
//                .frame(maxWidth: .infinity)
//                .padding(.top, 16)
//                .padding(.horizontal, 16)
//                .background(Color("defaultBackground"))
//            }
//            .ignoresSafeArea(.keyboard, edges: .bottom)
//        }
//        .toast(toast: $toast)
//        .edgesIgnoringSafeArea(.top)
//        .navigationBarTitleDisplayMode(.inline)
//        .navigationTitle(piggyBank.name)

//.toolbar {
//    ToolbarItem(placement: .topBarTrailing) {
//        NavigationLink {
//            // PiggyBankInfoView(piggyBank: piggyBank)
//        } label: {
//            Image(systemName: "slider.horizontal.3")
//        }
//    }
//}
//        .sheet(item: $tradeStatus) { status in
//            NavigationStack {
//                // 存取视图
//                TradeView(piggyBank: piggyBank, status: status) { result in
//                    switch result {
//                    case .invalidAmount:
//                        toast = ToastMessage(message: "Invalid Amount", status: .error)
//                        
//                    case .insufficientCurrentBalance:
//                        
//                        toast = ToastMessage(message: "Insufficient Balance", status: .error)
//                        
//                    case .piggyBankFull:
//                        toast = ToastMessage(message: "Piggy Bank Full", status: .error)
//                        
//                    case .deposited(let actualAmount):
//                        let amount = actualAmount.formatted(.number.precision(.fractionLength(2)))
//                        toast = ToastMessage(message: String(localized: "Deposited \(amount)"), status: .success)
//                        
//                    case .withdrawn(let actualAmount):
//                        let amount = actualAmount.formatted(.number.precision(.fractionLength(2)))
//                        toast = ToastMessage(message: String(localized: "Withdrawn \(amount)"), status: .success)
//                    }
//                }
//                .presentationDetents([.height(700), .large])
//                .presentationDragIndicator(.visible)
//            }
//        }
//        .background {
//            Background()
//        }
//    }
//    
//    // MARK: 图片区域
//    var imageSection: some View {
//        TabView {
//            // 第一页：存钱罐
//            // 存钱罐贴纸
//            piggyBank.iconImageView
//                .frame(maxWidth: 300, maxHeight: 200)
//                .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
//                .padding(.top, 100)
//            // 第二页和其他页：展示图片
//            ForEach(piggyBank.displayImageFileList, id: \.self) { name in
//                // 显示自定义图片
//                //                            AsyncOutlinedImageView(
//                //                                filename: name
//                //                            )
//            }
//        }
//        .ignoresSafeArea()
//        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 禁用默认指示器
//        .frame(height: 340)
//    }
//    
//    // MARK: 当前余额
//    var balanceSection: some View {
//        Text(verbatim: "123")
//    }
//    
//    // MARK: 存钱进度
//    var progressSection: some View {
//        Text(verbatim: "存钱进度")
//    }
//    
//    // MARK: 存钱概览
//    var statisticsSection: some View {
//        Text(verbatim: "存钱概览")
//    }
//}


struct DetailView: View {

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var tradeStatus: TradeType? = nil
    @State private var toast: ToastMessage?

    var piggyBank: PiggyBank
    let namespace: Namespace.ID
    let onDelete: () -> Void

    // MARK: - 存取记录统计

    private var records: [SavingsRecord] {
        piggyBank.records ?? []
    }

    private var totalDeposited: Double {
        records
            .filter { $0.saveMoney }
            .reduce(0) { $0 + $1.amount }
    }

    private var totalWithdrawn: Double {
        records
            .filter { !$0.saveMoney }
            .reduce(0) { $0 + $1.amount }
    }

    private var remainingAmount: Double? {
        guard let target = piggyBank.effectiveTargetAmount,
              target > 0 else {
            return nil
        }

        return max(target - piggyBank.currentBalance, 0)
    }

    private var isCompleted: Bool {
        piggyBank.progress == 1
    }

    var body: some View {

        ScrollView(showsIndicators: false) {

            VStack(spacing: 24) {

                // MARK: 存钱罐图片

                imageSection

                // MARK: 当前余额

                balanceSection

                // MARK: 存钱进度

                progressSection

                // MARK: 存钱概况

                statisticsSection

                // MARK: 定期存款

//                if piggyBank.isFixedDeposit {
                    fixedDepositSection
//                }

            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 30)
        }
        .background(Background())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    // PiggyBankInfoView(piggyBank: piggyBank)
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
            }
        }
        // MARK: 底部操作栏

        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomBar
        }

        .toast(toast: $toast)
        .navigationTitle(piggyBank.name)
        .navigationBarTitleDisplayMode(.inline)

        // MARK: 存取金额弹窗

        .sheet(item: $tradeStatus) { status in

            NavigationStack {

                TradeView(
                    piggyBank: piggyBank,
                    status: status
                ) { result in

                    switch result {

                    case .invalidAmount:
                        toast = ToastMessage(
                            message: "Invalid Amount",
                            status: .error
                        )

                    case .insufficientCurrentBalance:
                        toast = ToastMessage(
                            message: "Insufficient Balance",
                            status: .error
                        )

                    case .piggyBankFull:
                        toast = ToastMessage(
                            message: "Piggy Bank Full",
                            status: .error
                        )

                    case .deposited(let amount):
                        let value = amount.formatted(
                            .number.precision(.fractionLength(2))
                        )

                        toast = ToastMessage(
                            message: String(localized: "Deposited \(value)"),
                            status: .success
                        )

                    case .withdrawn(let amount):
                        let value = amount.formatted(
                            .number.precision(.fractionLength(2))
                        )

                        toast = ToastMessage(
                            message: String(localized: "Withdrawn \(value)"),
                            status: .success
                        )
                    }
                }
                .presentationDetents([.height(700), .large])
                .presentationDragIndicator(.visible)
            }
        }
    }

    // MARK: - 图片区域

    private var imageSection: some View {

        TabView {

            piggyBank.iconImageView
                .frame(maxWidth: 300, maxHeight: 200)
                .padding(.vertical, 20)

            ForEach(
                piggyBank.displayImageFileList,
                id: \.self
            ) { filename in

                AsyncOutlinedImageView(filename: filename)
                    .frame(maxWidth: 300, maxHeight: 200)
                    .padding(.vertical, 20)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .frame(height: 240)
    }

    // MARK: - 当前余额

    private var balanceSection: some View {

        VStack(spacing: 10) {

            Text("CURRENT BALANCE")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .tracking(1.2)

            Text(piggyBank.currentBalanceText)
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            HStack(spacing: 20) {

                amountLabel(
                    title: "Deposited",
                    amount: totalDeposited,
                    color: .green
                )

                amountLabel(
                    title: "Withdrawn",
                    amount: totalWithdrawn,
                    color: .secondary
                )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - 存取金额标签

    private func amountLabel(
        title: String,
        amount: Double,
        color: Color
    ) -> some View {

        VStack(spacing: 5) {

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(
                Currency.currencySymbol + " "
                + amount.formattedWithTwoDecimalPlaces()
            )
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
    }

    // MARK: - 存钱进度

    @ViewBuilder
    private var progressSection: some View {

        if let target = piggyBank.effectiveTargetAmount,
           target > 0,
           let progress = piggyBank.progress {

            VStack(alignment: .leading, spacing: 18) {

                HStack {

                    Text("Saving Progress")
                        .font(.headline)

                    Spacer()

                    Text(piggyBank.progressText(for: progress))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(AppColor.appColor)
                }

                ProgressView(value: progress)
                    .tint(AppColor.appColor)
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)

                HStack {

                    VStack(alignment: .leading, spacing: 5) {

                        Text("Saved")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(
                            Currency.currencySymbol + " "
                            + piggyBank.currentBalance
                                .formattedWithTwoDecimalPlaces()
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    }

                    Spacer()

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

                HStack {

                    if isCompleted {

                        Label(
                            "Goal Completed",
                            systemImage: "checkmark.circle.fill"
                        )
                        .foregroundStyle(.green)

                    } else {

                        Text("Remaining")
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text(
                            Currency.currencySymbol + " "
                            + (remainingAmount ?? 0)
                                .formattedWithTwoDecimalPlaces()
                        )
                        .fontWeight(.semibold)
                    }
                }
                .font(.subheadline)
            }
            .padding(20)
            .background(Color("defaultBackground"))
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    // MARK: - 存钱概况

    private var statisticsSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Overview")
                .font(.headline)

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {

                overviewItem(
                    title: "Created",
                    value: piggyBank.creationDate.formatted(
                        .dateTime.month(.abbreviated).day().year()
                    ),
                    icon: "calendar"
                )

                overviewItem(
                    title: "Deposits",
                    value: "\(records.filter { $0.saveMoney }.count)",
                    icon: "arrow.down.left"
                )

                overviewItem(
                    title: "Withdrawals",
                    value: "\(records.filter { !$0.saveMoney }.count)",
                    icon: "arrow.up.right"
                )

                if let expirationDate = piggyBank.optionalExpirationDate {

                    overviewItem(
                        title: "Deadline",
                        value: expirationDate.formatted(
                            .dateTime.month(.abbreviated).day().year()
                        ),
                        icon: "calendar.badge.clock"
                    )

                } else {

                    overviewItem(
                        title: "Transactions",
                        value: "\(records.count)",
                        icon: "list.bullet.rectangle"
                    )
                }
            }
        }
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

                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("defaultBackground"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - 定期存款

    private var fixedDepositSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack {

                Text("Automatic Savings")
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

                    Text(piggyBank.fixedDepositAmountText)
                        .font(.title3)
                        .fontWeight(.bold)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 5) {

                    Text("Next Deposit")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(
                        piggyBank.nextDepositDate.formatted(
                            .dateTime.month(.abbreviated).day()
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

    // MARK: - 底部操作栏

    private var bottomBar: some View {

        HStack(spacing: 12) {

            NavigationLink {

                AccessTimesView(piggyBank: piggyBank)

            } label: {

                Image(systemName: "list.dash")
                    .font(.headline)
                    .foregroundStyle(AppColor.darkGray)
                    .frame(width: 52, height: 52)
                    .background(
                        Color("defaultBackground"),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
            }

            Button {

                tradeStatus = .withdraw

            } label: {

                Image(systemName: "arrow.up.right")
                    .font(.headline)
                    .foregroundStyle(AppColor.darkGray)
                    .frame(width: 52, height: 52)
                    .background(
                        Color("defaultBackground"),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
            }

            Button {

                tradeStatus = .deposit

            } label: {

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
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color("defaultBackground"))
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
