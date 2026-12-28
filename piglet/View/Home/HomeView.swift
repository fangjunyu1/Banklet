//
//  HomeView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/1.
//
//  默认水平边距为 20
//

import SwiftUI
import SwiftData

// 存钱罐进度分类
enum ProgressStatusTab: Int, CaseIterable {
    case all
    case active
    case done
    
    var title: String {
        switch self {
        case .all: return "all"
        case .active: return "active"
        case .done: return "Done"
        }
    }
}

struct HomeView: View {
    @Namespace private var namespace
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) var context
    @Environment(AppStorageManager.self) var appStorage
    @State private var showCreateView = false
    @State private var showMoreInformation = false
    @State private var selectedTab: ProgressStatusTab = .all
    @State private var hiddenAmount = false
    @State private var selectedDeleteItem: PiggyBankItem? = nil
    // 吐司提示
    @State private var toastMessage: ToastMessage?
    
    let columns = [
        GridItem(.adaptive(minimum: 160, maximum: 200)),
        GridItem(.adaptive(minimum: 160, maximum: 200))
    ]
    
    @Query(
        sort: [
            SortDescriptor(\PiggyBank.isPinned, order: .reverse),
            SortDescriptor(\PiggyBank.sortOrder, order: .reverse),
            SortDescriptor(\PiggyBank.creationDate, order: .reverse)
        ]
    )
    var allPiggyBank: [PiggyBank]
    
    // 搜索文本框
    @State var searchText: String = ""
    // 视图容器宽度
    @State private var containerWidth: CGFloat = 0
    
    // 存钱罐总数
    private var totalPiggyBankCount: Int {
        allPiggyBank.count
    }
    
    // 创建存钱罐闭包
    let onCreatePiggyBank: () -> Void
    
    // 筛选存钱罐
    private func filteredPiggyBanks(
        from items: [PiggyBankItem]
    ) -> [PiggyBankItem] {

        items.filter { item in
            let matchesTab: Bool

            switch selectedTab {
            case .all:
                matchesTab = true
            case .active:
                matchesTab = item.progress != 1
            case .done:
                matchesTab = item.progress == 1
            }

            let matchesSearch = searchText.isEmpty ||
                item.piggyBank.name.localizedCaseInsensitiveContains(searchText)

            return matchesTab && matchesSearch
        }
    }
    
    // 全部存钱罐统计数据
    private func calculatePiggyBankStatistics() -> [PiggyBankItem] {
        allPiggyBank.map { piggyBank in
            let statistics = piggyBank.calculateStatistics()

            let progress = piggyBank.calculateProgress(
                balance: statistics.currentBalance
            )

            return PiggyBankItem(
                piggyBank: piggyBank,
                statistics: statistics,
                progress: progress
            )
        }
    }
    
    // 计算首页概览数据
    private func calculateOverview(
        from items: [PiggyBankItem]
    ) -> (
        totalAmount: Double,
        counts: [ProgressStatusTab: Int]
    ) {
        var totalAmount = 0.0

        var counts: [ProgressStatusTab: Int] = [
            .all: items.count,
            .active: 0,
            .done: 0
        ]

        // 遍历每个存钱罐的完成进度
        for item in items {
            totalAmount += item.statistics.currentBalance

            if item.progress == 1 {
                counts[.done, default: 0] += 1
            } else {
                counts[.active, default: 0] += 1
            }
        }

        return (totalAmount, counts)
    }
    
    var body: some View {
        
        let piggyBankStatistics = calculatePiggyBankStatistics()
        let overview = calculateOverview(from: piggyBankStatistics)
        
        ZStack {
            // 固定背景，不参与 ScrollView 的滚动
            BackgroundImgView()
            
            // 可滚动内容
            ScrollView(showsIndicators: false) {
                VStack {
                    // 如果有存钱罐
                    if !allPiggyBank.isEmpty {
                        VStack(spacing: 16) {
                            // 存钱概览视图
                            SavingsOverviewView (
                                totalCount: totalPiggyBankCount,
                                totalAmount: overview.totalAmount,
                                hiddenAmount: $hiddenAmount
                            )
                            
                            // 搜索视图
                            searchPiggyBankView
                            
                            // 标签按钮
                            ProgressStatusTabView(
                                counts: overview.counts,
                                selectedTab: $selectedTab
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        //  所有存钱罐列表
                        filterPiggyBankView(
                            width: containerWidth,
                            items: piggyBankStatistics
                        )
                        
                        // 底部空白
                        Spacer().frame(height: 80)
                    } else {
                        // 显示空白视图
                        emptyView
                    }
                }
            }
        }
        .toast(toast: $toastMessage)
        .navigationTitle("Piggy Bank")
        .frame(maxWidth: .infinity,maxHeight: .infinity)
        .onGeometryChange(for: CGFloat.self) { geometry in
            geometry.size.width
        } action: { newWidth in
            guard containerWidth != newWidth else {
                return
            }
            containerWidth = newWidth
        }
        .sheet(item: $selectedDeleteItem) { item in
            HomeDeleteSheet(
                toast: $toastMessage,
                item: $selectedDeleteItem)
            .presentationDetents([.height(300), .height(350)])
        }
    }
    
    // 存款概览
    private struct SavingsOverviewView: View {
        var totalCount: Int
        var totalAmount: Double
        @Binding var hiddenAmount: Bool
        
        var body: some View {
            HStack(spacing: 6) {
                Text("Piggy Bank")
                    .foregroundStyle(AppColor.gray)
                
                Text("\(totalCount)")
                    .fontWeight(.semibold)
                
                Spacer(minLength: 12)
                
                Text("Deposit Amount")
                    .foregroundStyle(AppColor.gray)
                
                Text(
                    Currency.currencySymbol + " "
                    + (hiddenAmount ? "* * * *" : totalAmount.formattedWithTwoDecimalPlaces())
                )
                .fontWeight(.semibold)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .onTapGesture {
                    hiddenAmount.toggle()
                }
            }
            .font(.subheadline)
            .padding(.top, 16)
        }
    }
    
    // 搜索栏视图
    private var searchPiggyBankView: some View {
        HStack {
            Image("search")
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 16)
                .foregroundStyle(AppColor.gray)
            TextField("search_piggy_banks", text: $searchText)
                .font(.subheadline)
                .submitLabel(.done)
            if !searchText.isEmpty {
                Button(action: {
                    // 清理输入框内容
                    searchText = ""
                }, label: {
                    Image("close")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 20)
                        .foregroundStyle(AppColor.gray)
                })
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(AppColor.lightGray)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    // 存钱罐标签（全部、进行中、完成） Tab 视图
    private struct ProgressStatusTabView: View {
        var counts: [ProgressStatusTab: Int]
        @Binding var selectedTab: ProgressStatusTab
        
        var body: some View {
            ScrollView(.horizontal) {
                HStack(spacing: 16) {
                    ForEach(ProgressStatusTab.allCases, id: \.rawValue) { tab in
                        
                        let count = counts[tab, default: 0]
                        let isSelected = selectedTab == tab
                        
                        if count != 0 {
                            Button(action: {
                                selectedTab = tab
                            }, label: {
                                HStack {
                                    Text(LocalizedStringKey(tab.title))
                                    Text("\(count)")
                                }
                                .font(.footnote)
                                .foregroundStyle(isSelected ? .defaultBackground : .inverseBackground)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 12)
                                .background(isSelected ? .inverseBackground : .defaultBackground)
                                .cornerRadius(10)
                            })
                        }
                    }
                    Spacer()
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    // 动态计算行列
    private func calculateColumnCount(width: CGFloat) -> Int {
        
        let minColumnWidth: CGFloat = 170
        let spacing: CGFloat = 15
        
        let count = Int(
            (width + spacing) / (minColumnWidth + spacing)
        )
        
        return max(2, count)
    }
    
    // 轮流分配队列
    private func distributePiggyBanks(
        _ items: [PiggyBankItem],
        columnCount: Int
    ) -> [[PiggyBankItem]] {

        var columns = Array(
            repeating: [PiggyBankItem](),
            count: columnCount
        )

        for (index, item) in items.enumerated() {
            let columnIndex = index % columnCount
            columns[columnIndex].append(item)
        }

        return columns
    }
    
    // 存钱罐列表
    private func filterPiggyBankView(
        width: CGFloat,
        items: [PiggyBankItem]
    ) -> some View {

        // 动态计算获得列数
        let count = calculateColumnCount(width: width)

        // 获取筛选后的存钱罐列表
        let filteredItems = filteredPiggyBanks(from: items)

        // 获取存钱罐队列
        let columns = distributePiggyBanks(
            filteredItems,
            columnCount: count
        )

        // 列表间距
        let spacing: CGFloat = 0

        let columnWidth = max(
            0,
            (width - spacing * CGFloat(count - 1)) / CGFloat(count)
        )

        return HStack(alignment: .top, spacing: spacing) {
            ForEach(columns.indices, id: \.self) { index in
                LazyVStack(spacing: 30) {
                    ForEach(
                        columns[index],
                        id: \.piggyBank.persistentModelID
                    ) { item in
                        piggyBankNavigationLink(
                            selectedDeleteItem: $selectedDeleteItem,
                            namespace: namespace,
                            piggyBankItem: item,
                            progress: item.progress,
                            width: columnWidth
                        )
                    }
                }
                .frame(width: columnWidth)
            }
        }
    }
    
    // 存钱罐卡片
    private struct PiggyBankCard: View {
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.modelContext) var context
        var piggyBankItem: PiggyBankItem
        let progress: Double?
        
        let width: CGFloat
        let namespace: Namespace.ID
        let onDelete: () -> Void
        
        init(
            piggyBankItem: PiggyBankItem,
            progress: Double?,
            width: CGFloat,
            namespace: Namespace.ID,
            onDelete: @escaping () -> Void
        ) {
            let padding = 20.0
            
            self.piggyBankItem = piggyBankItem
            self.progress = progress
            self.width = width - padding * 2
            self.namespace = namespace
            self.onDelete = onDelete
        }
        
        var body: some View {
            let safeWidth = width.isFinite ? max(0, width) : 0
            
            let progressText = progress.map {
                piggyBankItem.piggyBank.progressText(for: $0)
            }
            
            let piggyBank = piggyBankItem.piggyBank
            
            VStack(spacing: 2) {
                // 存满后显示
                if progress == 1  {
                    HStack {
                        Text("Finished")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .padding(.vertical, 4)
                            .padding(.horizontal, 14)
                            .foregroundStyle(AppColor.green)
                            .background(Color("defaultBackground"))
                            .cornerRadius(16)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 5)
                }
                
                // 存钱罐贴纸
                piggyBank.iconImageView
                    .frame(width: safeWidth)
                    .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
                
                // 存钱罐名称
                HStack {
                    OutlinedText(
                        text: piggyBank.name,
                        fontSize: 16,
                        fontWeight: .bold,
                        foregroundColor: AppColor.inverseBackground,
                        strokeColor: AppColor.defaultBackground,
                        strokeWidth: 10,
                        maxWidth: width
                    )
                    .offset(x: piggyBank.isPinned ? -10 : 0)
                    .overlay(alignment: .trailing) {
                        if piggyBank.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.gray)
                                .frame(width: 30, height: 30)
                                .offset(x: 10)
                        }
                    }
                }
                
                // 存钱进度，存满则不显示
                if let progress,
                   progress < 1 {
                    Text(verbatim: progressText ?? "")
                        .fontWeight(.semibold)
                        .font(.subheadline)
                        .foregroundStyle(AppColor.gray)
                }
            }
            .contentShape(Rectangle())
            .contextMenu {
                Button {
                    piggyBank.isPinned.toggle()
                    try? context.save()
                } label: {
                    Label(
                        piggyBank.isPinned ? "unpin" : "pin",
                        systemImage: piggyBank.isPinned ? "pin.slash" : "pin"
                    )
                }
                
                Button(role: .destructive) {
                    // 删除逻辑
                    onDelete()
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }
    
    private struct piggyBankNavigationLink: View {
        @Binding var selectedDeleteItem: PiggyBankItem?
        var namespace: Namespace.ID
        var piggyBankItem: PiggyBankItem
        var progress: Double?
        var width: CGFloat
        
        var body: some View {
            let piggyBank = piggyBankItem.piggyBank
            
            NavigationLink {
                // 在 iOS 18 中新增缩放导航转场动画
                // navigationTransition 标记目标页面的导航转场效果
                if #available(iOS 18.0, *) {
                    DetailView(
                        piggyBankItem: piggyBankItem,
                        namespace: namespace
                    ) {
                        selectedDeleteItem = piggyBankItem
                    }
                    .navigationTransition(
                        .zoom(
                            sourceID: piggyBank.id,
                            in: namespace
                        )
                    )
                } else {
                    DetailView(
                        piggyBankItem: piggyBankItem,
                        namespace: namespace
                    ) {
                        selectedDeleteItem = piggyBankItem
                    }
                }
            } label: {
                // 在 iOS 18 中新增缩放导航转场动画
                // matchedTransitionSource 标记导航转场的起始视图
                if #available(iOS 18.0, *) {
                    PiggyBankCard(
                        piggyBankItem: piggyBankItem,
                        progress: progress,
                        width: width,
                        namespace: namespace
                    ) {
                        selectedDeleteItem = piggyBankItem
                    }
                    .matchedTransitionSource(
                        id: piggyBank.id,
                        in: namespace
                    )
                } else {
                    PiggyBankCard(
                        piggyBankItem: piggyBankItem,
                        progress: progress,
                        width: width,
                        namespace: namespace
                    ) {
                        selectedDeleteItem = piggyBankItem
                    }
                }
            }
        }
    }
    
    // 空存钱罐
    private var emptyView: some View {
        VStack {
            Spacer()
                .frame(height: 50)
            LottieView(filename: "EmptyBanklet", isPlaying: true, playCount: 0, isReversed: false)
                .scaledToFit()
                .scaleEffect(1.3)
                .frame(maxHeight: 180)
                .frame(maxWidth: 500)
            Spacer().frame(height: 30)
            // 文字内容
            VStack(spacing: 20) {
                // 标题
                Text("No piggy bank?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                // 副标题
                Text("Let the piggy bank record your every growth and expectation.")
                    .font(.footnote)
                    .padding(.horizontal,30)
                    .modifier(GrayTextModifier())
                    .multilineTextAlignment(.center)
            }
            Spacer().frame(height: 50)
            Button(action:{
                // 振动
                HapticManager.shared.selectionChanged()
                // 创建存钱罐
                onCreatePiggyBank()
            },label: {
                Text("Create")
                    .modifier(ButtonModifier())
            })
            Spacer()
        }
    }
}


// 删除存钱罐视图
private struct HomeDeleteSheet: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.modelContext) var context
    @Binding var toast: ToastMessage?
    @Binding var item: PiggyBankItem?
    var body: some View {
        VStack {
            VStack(spacing: 24) {
                // 删除存钱罐标题和关闭图标
                HStack {
                    // 删除存钱罐
                    Text("Delete Piggy Bank")
                        .modifier(Title2Modifier())
                    
                    Spacer()
                    
                    // 关闭视图
                    Button(action: {
                        item = nil
                    }, label: {
                        Image("close1")
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 20)
                            .foregroundStyle(AppColor.gray)
                    })
                }
                .padding(.bottom, 10)
                .padding(.horizontal, 20)
                
                // 存钱罐信息
                HStack {
                    // 存钱罐贴纸
                    if let item = item {
                        // 存钱罐贴纸
                        VStack {
                            if item.piggyBank.customImageFileName != nil {
                                // 显示自定义图片
                                item.piggyBank.iconImageView
                            } else {
                                // 显示默认图标
                                OutlinedImageView(
                                    name: item.piggyBank.getImg
                                )
                            }
                        }
                        .frame(maxWidth: 150)
                        .frame(maxHeight: 130)
                        .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
                    }
                    
                    VStack {
                        OutlinedText(
                            text: item?.piggyBank.name ?? "None",
                            fontSize: 16,
                            fontWeight: .bold,
                            foregroundColor: .black,
                            strokeColor: .white,
                            strokeWidth: 10,
                            maxWidth: 100
                        )
                        Text(verbatim: item?.progress?.formatted(.percent.precision(.fractionLength(0...1))) ?? "0%")
                            .fontWeight(.semibold)
                            .font(.subheadline)
                            .foregroundStyle(AppColor.gray)
                    }
                }
                .padding(.horizontal, 20)
                
                // 存钱罐删除注释
                Text(
                    String(
                        format: NSLocalizedString(
                            "delete_piggy_bank_warning",
                            comment: ""
                        ),
                        item?.statistics.recordCount ?? 0
                    )
                )
                .modifier(FootNoteModifier1())
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 20)
            }
            Spacer()
            
            // 取消和删除按钮
            HStack {
                // 取消按钮
                Button(action: {
                    item = nil
                }, label: {
                    Text("Cancel")
                        .fontWeight(.bold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 10)
                        .frame(width: 140, height: 50)
                        .foregroundStyle(Color.inverseBackground)
                        .background(Color.defaultBackground)
                        .cornerRadius(16)
                })
                
                Spacer()
                    .frame(width: 20)
                
                Button(role: .destructive) {
                    guard let item else { return }
                    do {
                        // 删除存钱罐的全部图片
                        try ImageManager.deleteAllImage(piggyBank: item.piggyBank)
                        
                        // 删除存钱罐
                        context.delete(item.piggyBank)
                        
                        // 保存数据
                        try context.save()
                        
                        // 关闭当前视图
                        self.item = nil
                        
                        toast = ToastMessage(
                            message: "Deleted successfully",
                            status: .success
                        )
                        
                    } catch {
                        toast = ToastMessage(
                            message: "Failed to delete",
                            status: .error
                        )
                    }
                } label: {
                    Text("Delete")
                        .fontWeight(.bold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 10)
                        .frame(width: 140, height: 50)
                        .foregroundStyle(.white)
                        .background(.red)
                        .cornerRadius(16)
                }
            }
            .padding(.horizontal, 30)
        }
        .padding(.top, 30)
        .background {
            if #available(iOS 26, *) {
                // iOS 26 及以上版本，保留系统默认的 Sheet 背景
            } else {
                // iOS 26 以下版本，添加灰色背景
                Background()
            }
        }
    }
}


#Preview {
    RootView()
        .modelContainer(PiggyBank.preview)
        .environment(SoundManager.shared) // 加载音乐环境
        .environment(AppStorageManager.shared)    // 加载 UserDefaults 属性环境
        .environment(IAPManager.shared)    // 加载内购商品环境
        .environment(ModelConfigManager.shared)    // 加载 iCloud 配置环境
        .modelContainer(ModelContainerManager.shared.container)   // 加载 iCloud 容器环境
}
