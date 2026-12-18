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
        case .done: return "done"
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
    @State private var selectedDeleteItem: PiggyBank? = nil
    // 吐司提示
    @State private var toastMessage: ToastMessage?
    
    let columns = [
        GridItem(.adaptive(minimum: 160, maximum: 200)),
        GridItem(.adaptive(minimum: 160, maximum: 200))
    ]
    
    @Query
    var allPiggyBank: [PiggyBank]
    
    // 排序存钱罐列表
    private var sortedPiggyBanks: [PiggyBank] {
        allPiggyBank.sorted {
            if $0.pinnedSortOrder != $1.pinnedSortOrder {
                return $0.pinnedSortOrder > $1.pinnedSortOrder
            }
            
            if $0.sortOrder != $1.sortOrder {
                return $0.sortOrder > $1.sortOrder
            }
            
            return $0.creationDate > $1.creationDate
        }
    }
    
    // 搜索文本框
    @State var searchText: String = ""
    // 视图容器宽度
    @State private var containerWidth: CGFloat = 0
    
    // 搜索存钱罐
    private var filteredPiggyBanks: [PiggyBank] {
        let filtered = switch selectedTab {
        case .all:
            sortedPiggyBanks
        case .active:
            sortedPiggyBanks.filter {
                $0.progressStatus == .active
            }
        case .done:
            sortedPiggyBanks.filter {
                $0.progressStatus == .done
            }
        }
        
        return filtered.filter {
            searchText.isEmpty ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    // 存钱罐总数
    private var totalPiggyBankCount: Int {
        allPiggyBank.count
    }
    
    // 存入总金额
    private var totalAmount: Double {
        allPiggyBank.reduce(0) { $0 + $1.currentBalance }
    }
    
    // 存钱罐数量
    var piggyBankCounts: [ProgressStatusTab: Int] {
        var counts: [ProgressStatusTab: Int] = [
            .all: allPiggyBank.count,
            .active: 0,
            .done: 0
        ]
        
        for piggyBank in allPiggyBank {
            switch piggyBank.progressStatus {
            case .all:
                break
            case .active:
                counts[.active, default: 0] += 1
            case .done:
                counts[.done, default: 0] += 1
            }
        }
        
        return counts
    }
    
    // 创建存钱罐闭包
    let onCreatePiggyBank: () -> Void
    
    var body: some View {
        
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
                            savingsOverviewView
                            // 搜索视图
                            searchPiggyBankView
                            // 标签按钮
                            progressStatusTabView
                        }
                        .padding(.horizontal, 20)
                        // 所有存钱罐列表
                        filterPiggyBankView(width: containerWidth)
                        // 底部空白
                        Spacer().frame(height: 150)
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
            print("geometry.size.width:\(geometry.size.width)")
            return geometry.size.width
        } action: { newWidth in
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
    private var savingsOverviewView: some View {
        HStack(spacing: 6) {
            Text("Piggy Bank")
                .foregroundStyle(AppColor.gray)
            
            Text("\(totalPiggyBankCount)")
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
    private var progressStatusTabView: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 16) {
                ForEach(ProgressStatusTab.allCases, id: \.rawValue) { tab in
                    let isSelected = selectedTab == tab
                    if piggyBankCounts[tab] != 0 {
                        Button(action: {
                            selectedTab = tab
                        }, label: {
                            HStack {
                                Text(LocalizedStringKey(tab.title))
                                Text("\(piggyBankCounts[tab] ?? 0)")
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
        _ items: [PiggyBank],
        columnCount: Int
    ) -> [[PiggyBank]] {
        
        var columns = Array(
            repeating: [PiggyBank](),
            count: columnCount
        )
        
        for (index, item) in items.enumerated() {
            let columnIndex = index % columnCount
            columns[columnIndex].append(item)
        }
        
        return columns
    }
    
    // 存钱罐列表
    private func filterPiggyBankView(width: CGFloat) -> some View {
        
        // 动态计算获得列数
        let count = calculateColumnCount(
            width: width
        )
        
        let columns = distributePiggyBanks(
            filteredPiggyBanks,
            columnCount: count
        )
        
        let spacing: CGFloat = 0
        
        let columnWidth = max(
            0,
            (width - spacing * CGFloat(count - 1)) / CGFloat(count)
        )
        
        print("""
        width: \(width)
        count: \(count)
        columnWidth: \(columnWidth)
        """)
        
        return HStack(alignment: .top, spacing: spacing) {
            ForEach(columns.indices, id: \.self) { index in
                VStack(spacing: 30) {
                    ForEach(
                        columns[index],
                        id: \.persistentModelID
                    ) { piggyBank in
                        
                        NavigationLink {
                            // 在 iOS 18 中新增缩放导航转场动画
                            // navigationTransition 标记目标页面的导航转场效果
                            if #available(iOS 18.0, *) {
                                HomeDetailView(
                                    piggyBank: piggyBank,
                                    namespace: namespace
                                ) {
                                    selectedDeleteItem = piggyBank
                                }
                                .navigationTransition(
                                    .zoom(
                                        sourceID: piggyBank.id,
                                        in: namespace
                                    )
                                )
                            } else {
                                HomeDetailView(
                                    piggyBank: piggyBank,
                                    namespace: namespace
                                ) {
                                    selectedDeleteItem = piggyBank
                                }
                            }
                        } label: {
                            // 在 iOS 18 中新增缩放导航转场动画
                            // matchedTransitionSource 标记导航转场的起始视图
                            if #available(iOS 18.0, *) {
                                PiggyBankCard(
                                    piggyBank: piggyBank,
                                    width: columnWidth,
                                    namespace: namespace,
                                ) {
                                    selectedDeleteItem = piggyBank
                                }
                                .background(Color.blue)
                                .matchedTransitionSource(
                                    id: piggyBank.id,
                                    in: namespace
                                )
                            } else {
                                PiggyBankCard(
                                    piggyBank: piggyBank,
                                    width: columnWidth,
                                    namespace: namespace
                                ) {
                                    selectedDeleteItem = piggyBank
                                }
                                .background(Color.blue)
                            }
                        }
                        
                        piggyBankNavigationLink(
                            piggyBank: piggyBank
                        )
                        .font(.footnote)
                        .foregroundStyle(Color.darkGray)
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(10)
                        //                        piggyBankNavigationLink(selectedDeleteItem: $selectedDeleteItem, namespace: namespace, piggyBank: piggyBank)
                    }
                }
                .background(Color.red)
                .frame(width: columnWidth)
            }
        }
    }
    
    // 存钱罐卡片
    private struct PiggyBankCard: View {
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.modelContext) var context
        var piggyBank: PiggyBank
        let width: CGFloat
        let namespace: Namespace.ID
        let onDelete: () -> Void
        
        init(piggyBank: PiggyBank, width: CGFloat, namespace: Namespace.ID, onDelete: @escaping () -> Void) {
            let padding = 20.0
            self.piggyBank = piggyBank
            self.width = width - padding * 2
            self.namespace = namespace
            self.onDelete = onDelete
        }
        
        var body: some View {
            VStack(spacing: 2) {
                // 存满后显示
                if let progress = piggyBank.progress,
                   progress == 1  {
                    HStack {
                        Text(verbatim: "已完成")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .padding(.vertical, 4)
                            .padding(.horizontal, 14)
                            .foregroundStyle(AppColor.green)
                            .background(Color("defaultBackground"))
                            .cornerRadius(16)
                        Spacer()
                    }
                    .padding(.bottom, 5)
                }
                
                // 存钱罐贴纸
                Group {
                    if piggyBank.customImageFileName != nil {
                        // 显示自定义图片
                        piggyBank.iconImageView
                    } else {
                        // 显示默认图标
                        OutlinedImageView(
                            name: piggyBank.getImg
                        )
                    }
                }
                .frame(width: width)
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
                if let progress = piggyBank.progress,
                   let progressText = piggyBank.progressText,
                   progress < 1 {
                    Text(verbatim: progressText)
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
        let piggyBank: PiggyBank
        
        var body: some View {
            let _ = print("""
            子视图重新计算
            记录数：\(piggyBank.records?.count ?? 0)
            余额：\(piggyBank.currentBalance)
            """)
            
            VStack {
                Text(piggyBank.name ?? "nil")
                Text("\(piggyBank.currentBalance.formattedWithTwoDecimalPlaces())")
            }
            .font(.footnote)
            .multilineTextAlignment(.center)
        }
    }
    
    //    private struct piggyBankNavigationLink: View {
    //        @Binding var selectedDeleteItem: PiggyBank?
    //        var namespace: Namespace.ID
    //        var piggyBank: PiggyBank
    //
    //        var body: some View {
    //
    //            let _ = print("""
    //               piggyBankNavigationLink body 重新计算
    //               名称：\(piggyBank.name ?? "nil")
    //               记录数：\(piggyBank.records?.count ?? 0)
    //               余额：\(piggyBank.currentBalance)
    //               """)
    //
    //
    //            NavigationLink {
    //                // 在 iOS 18 中新增缩放导航转场动画
    //                // navigationTransition 标记目标页面的导航转场效果
    //                if #available(iOS 18.0, *) {
    //                    HomeDetailView(
    //                        piggyBank: piggyBank,
    //                        namespace: namespace
    //                    ) {
    //                        selectedDeleteItem = piggyBank
    //                    }
    //                    .navigationTransition(
    //                        .zoom(
    //                            sourceID: piggyBank.id,
    //                            in: namespace
    //                        )
    //                    )
    //                } else {
    //                    HomeDetailView(
    //                        piggyBank: piggyBank,
    //                        namespace: namespace
    //                    ) {
    //                        selectedDeleteItem = piggyBank
    //                    }
    //                }
    //            } label: {
    //                // 在 iOS 18 中新增缩放导航转场动画
    //                // matchedTransitionSource 标记导航转场的起始视图
    //                if #available(iOS 18.0, *) {
    //                    PiggyBankCard(
    //                        piggyBank: piggyBank,
    //                        namespace: namespace
    //                    ) {
    //                        selectedDeleteItem = piggyBank
    //                    }
    //                    .matchedTransitionSource(
    //                        id: piggyBank.id,
    //                        in: namespace
    //                    )
    //                } else {
    //                    PiggyBankCard(
    //                        piggyBank: piggyBank,
    //                        namespace: namespace
    //                    ) {
    //                        selectedDeleteItem = piggyBank
    //                    }
    //                }
    //            }
    //        }
    //    }
    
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
    @Binding var item: PiggyBank?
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
                        Group {
                            if item.customImageFileName != nil {
                                // 显示自定义图片
                                item.iconImageView
                            } else {
                                // 显示默认图标
                                OutlinedImageView(
                                    name: item.getImg
                                )
                            }
                        }
                        .frame(maxWidth: 150)
                        .frame(maxHeight: 130)
                        .shadow(color: colorScheme == .light ? .gray : .black.opacity(0.5), radius: 2, x:0, y: 3)
                    }
                    
                    VStack {
                        OutlinedText(
                            text: item?.name ?? "None",
                            fontSize: 16,
                            fontWeight: .bold,
                            foregroundColor: .black,
                            strokeColor: .white,
                            strokeWidth: 10,
                            maxWidth: 100
                        )
                        Text(verbatim: item?.progressText ?? "0")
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
                        item?.records?.count ?? 0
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
                    print("取消删除操作")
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
                        try ImageManager.deleteAllImage(piggyBank: item)
                        
                        // 删除存钱罐
                        context.delete(item)
                        
                        // 保存数据
                        try context.save()
                        
                        // 关闭当前视图
                        self.item = nil
                        
                        toast = ToastMessage(
                            message: "Deleted successfully",
                            status: .success
                        )
                        
                        print("删除成功")
                        
                    } catch {
                        toast = ToastMessage(
                            message: "Failed to delete",
                            status: .error
                        )
                        print("删除存钱罐失败: \(error)")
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
