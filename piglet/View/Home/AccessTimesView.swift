//
//  AccessTimesView.swift
//  piglet
//
//  Created by 方君宇 on 2025/11/3.
//

import SwiftUI
import SwiftData

enum AccessTimesType: CaseIterable {
    case all
    case deposit
    case withdraw
}

struct AccessTimesView: View {
    @Environment(\.modelContext) var modelContext   // 容器colorScheme上下文
    var piggyBank: PiggyBank
    
    @State private var type: AccessTimesType = .all
    @State private var toast: ToastMessage?
    @State private var selectedBank: PiggyBank? = nil
    
    // 累计存入/取出金额
    func calculateAmount(_ saveMoney: Bool) -> Double {
        guard let records = piggyBank.records else {
            return 0
        }
        return records
            .filter { $0.saveMoney == saveMoney ? true : false }
            .reduce(0) { $0 + $1.amount }
    }
    
    var filterRecords: [SavingsRecord] {
        guard let records = piggyBank.records else {
            return []
        }

        switch type {
        case .all:
            return records
        case .deposit:
            return records.filter { $0.saveMoney }
        case .withdraw:
            return records.filter { !$0.saveMoney }
        }
    }
    
    // 日期分组的列表,返回 [Date,[SavingsRecord]] 数组
    var groupedRecords: [(date: Date,records:[SavingsRecord])] {
        let calendar = Calendar.current
        // 用字典按“年月”分组
        // Dictionary(grouping:) 根据闭包返回的 Key
        // 自动将相同 Key 对应的元素收集到同一个数组中
        // 例如：[DateComponents: [SavingsRecord]]
        let groups = Dictionary(
            grouping: filterRecords
        ) { record in
            calendar.dateComponents(
                [.year, .month],
                from: record.date
            )
        }
        
        // 返回按日期降序的数组
        return groups
        // map 解构 components, records 元组
            .map { (components, records) in
                // 将 components 转换为 date
                (
                    date: calendar.date(from: components)!,
                    records: records.sorted {
                        $0.date > $1.date
                    }
                )
            }
            .sorted { $0.date > $1.date }
    }
    
    // 删除存取记录
    func removeGroupedRows(_ offsets: IndexSet, from record: [SavingsRecord]) throws {
        let itemToRemove = offsets.map { record[$0] }
        
        withAnimation {
            for item in itemToRemove {
                let piggyBank = item.piggyBank
                if let index = piggyBank?.records?.firstIndex(of: item) {
                    piggyBank?.records?.remove(at: index)
                }
                modelContext.delete(item)
            }
        }
        
        try modelContext.save()
    }
    
    // 计算偏移量
    func calculateCheap(type: AccessTimesType, width: CGFloat) -> CGFloat {
        switch type {
        case .all:
            0
        case .deposit:
            width / 3
        case .withdraw:
            width / 3 * 2
        }
    }
    
    var body: some View {
        // 存钱罐列表
        List {
            // 1、存取 Picker 选项
            accessTimesPicker
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)) // 上下间隔 0
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear) // 保证行之间显示背景间隔
            
            // 2、存取统计信息
            accessTimesTotal
                .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 0, trailing: 0)) // 上间隔 12
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear) // 保证行之间显示背景间隔
            
            // 3、存取记录列表
            if !groupedRecords.isEmpty {
                accessTimesRecords
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)) // 上下间隔 0
                    .listRowBackground(Color.clear) // 保证行之间显示背景间隔
                    .listRowSeparator(.hidden)
            } else {
                accessTimesNoRecords
                    .listRowInsets(EdgeInsets(top: 16, leading: 0, bottom: 0, trailing: 0)) // 上间隔 16
                    .listRowBackground(Color.clear) // 保证行之间显示背景间隔
                    .listRowSeparator(.hidden)
            }
            
        }
        .listStyle(.plain)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: 6)
        }
        .navigationTitle("Access records")
        .modifier(BackgroundModifier())
        .toast(toast: $toast)
    }
    
    // MARK: 1、顶部 Picker 选项
    var accessTimesPicker: some View {
        HStack(spacing: 0) {
            ForEach(AccessTimesType.allCases, id: \.self) { item in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        type = item
                    }
                } label: {
                    title(for: item)
                        .font(.footnote)
                        .fontWeight(.medium)
                        .foregroundStyle(
                            type == item
                            ? AppColor.inverseBackground
                            : AppColor.gray
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .background {
            GeometryReader { geo in
                let segmentWidth = geo.size.width / 3
                RoundedRectangle(cornerRadius: 8)
                    .fill(AppColor.defaultBackground)
                    .frame(width: segmentWidth)
                    .offset(x: calculateCheap(type: type, width: geo.size.width))
            }
        }
    }
    
    // MARK: 2、统计信息
    var accessTimesTotal: some View {
        HStack {
            // 累计存入
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Total Deposited")
                        .font(.caption)
                        .foregroundStyle(Color.gray)
                    HStack {
                        Text(Currency.currencySymbol)
                        Text("\(calculateAmount(true).formatted())")
                    }
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(AppColor.green)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(width:20, height: 40)
            
            // 累计取出
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Total Withdrawn")
                        .font(.caption)
                        .foregroundStyle(Color.gray)
                    
                    HStack {
                        Text(Currency.currencySymbol)
                        Text("\(calculateAmount(false).formatted())")
                    }
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(AppColor.red)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .background(AppColor.defaultBackground)
        .cornerRadius(10)
    }
    
    // MARK: 3、存取记录列表
    var accessTimesRecords: some View {
        ForEach(groupedRecords, id:\.date) { group in
            Section(header:
                groupRecordsHeader(group: group)
            ) {
                ForEach(
                    Array(group.records.enumerated()),
                    id: \.element.id
                ) { index, record in
                    recordView(record: record)
                        .overlay(alignment: .bottom) {
                            if index != group.records.count - 1 {
                                Divider()
                            }
                        }
                        .listRowBackground (
                            UnevenRoundedRectangle(
                                topLeadingRadius: index == 0 ? 10 : 0,
                                bottomLeadingRadius: index == group.records.count - 1 ? 10 : 0,
                                bottomTrailingRadius: index == group.records.count - 1 ? 10 : 0,
                                topTrailingRadius: index == 0 ? 10 : 0
                            )
                            .fill(AppColor.defaultBackground)
                        )
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)) // 上下间隔 0
                        .listRowSeparator(.hidden)
                }
                .onDelete { offsets in
                    do {
                        try removeGroupedRows(offsets, from: group.records)
                        toast = ToastMessage(message: "Deleted successfully", status: .success)
                        print("删除成功")
                    } catch {
                        toast = ToastMessage(message: "Failed to delete", status: .success)
                        print("删除失败")
                    }
                }
            }
        }
    }
    
    // MARK: 4、没有存取记录
    var accessTimesNoRecords: some View {
        VStack(spacing: 10) {
            Text("No Records")
                .fontWeight(.bold)
                .foregroundStyle(AppColor.inverseBackground)
            Text("No Matching Records")
                .font(.footnote)
                .foregroundStyle(Color.gray)
                .multilineTextAlignment(.center)
        }
        .frame(minHeight: 120)
        .frame(maxWidth: .infinity)
        .background(AppColor.defaultBackground)
        .cornerRadius(10)
    }
    
    // 月份 - 顶部标题
    private func groupRecordsHeader(
        group: (date: Date,records:[SavingsRecord])
    ) -> some View {
        var dateString: String {
            group.date.formatted(.dateTime.year().month())
        }
        
        var recordCount: String {
            let saveCount = group.records
                .map {
                    $0.saveMoney ? $0.amount : -$0.amount
                }
                .reduce(0) { $0 + $1 }
            
            if saveCount == 0 {
                return "0"
            } else if saveCount > 0 {
                return "+ \(saveCount.formatted())"
            } else {
                return " - \(abs(saveCount).formatted())"
            }
        }
        
        return HStack {
            Text(dateString)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(AppColor.darkGray)
            Spacer()
            Text(recordCount)
                .font(.caption)
                .foregroundStyle(AppColor.plainGray)
        }
        .padding(.vertical, 10)
        //        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
    }
    
    // 存取记录视图
    private func recordView(record: SavingsRecord) -> some View {
        HStack(spacing: 15) {
            // 1、存取记录图标
            Image(systemName: record.saveMoney ? "arrow.down.left" : "arrow.up.right")
                .imageScale(.small)
                .fontWeight(.bold)
                .foregroundColor(record.saveMoney ? AppColor.green : AppColor.red)
                .padding(.trailing, 5)
            
            // 2、存取记录备注、时间
            VStack(spacing: 6) {
                // 存钱罐名称
                HStack {
                    // 默认显示备注，无备注显示存入/取出
                    if let note = record.note, !note.isEmpty {
                        Text(note)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    } else {
                        Text(record.saveMoney ? "Deposit" : "Withdraw")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    // 如果是定期存款，显示定期标识
                    Text("Regular")
                        .font(.subheadline)
                        .textScale(.secondary)
                        .foregroundColor(.white)
                        .padding(.horizontal,6)
                        .background(Color.blue)
                        .cornerRadius(5)
                        .opacity(record.type == SavingsRecordType.automatic.rawValue ? 1 : 0)
                    Spacer()
                }
                // 存取时间、备注和存入/取出
                HStack {
                    let formattedDate = record.date.formatted(
                        Date.FormatStyle()
                            .year()
                            .month()
                            .day()
                            .hour()
                            .minute()
                    )
                    Text(formattedDate)
                        .font(.caption2)
                        .foregroundColor(.gray)
                    Spacer()
                }
            }
            
            // 3、存钱罐金额
            Group {
                if record.amount == 0 {
                    Text("0")
                } else if record.saveMoney {
                    Text("+ \(record.amount.formatted())")
                } else {
                    Text(" - \(abs(record.amount).formatted())")
                }
            }
            .fontWeight(.medium)
            .foregroundStyle(record.saveMoney ? AppColor.green : AppColor.red)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
    }
    
    private func title(for type: AccessTimesType) -> Text {
        switch type {
        case .all:
            Text("all") + Text(" \(piggyBank.records?.count ?? 0)")
        case .deposit:
            Text("Deposit")
        case .withdraw:
            Text("Withdraw")
        }
    }
}

private struct PreviewView: View {
    @State private var container = PiggyBank.preview
    var body: some View {
        PreviewAccessTimesView()
            .modelContainer(container)
    }
}
private struct PreviewAccessTimesView: View {
    @Query var piggyBanks: [PiggyBank]
    var body: some View {
        NavigationStack {
            AccessTimesView(piggyBank: piggyBanks[0])
        }
    }
}

#Preview {
    PreviewAccessTimesView()
        .modelContainer(PiggyBank.preview)
        .environment(AppStorageManager.shared)
        .environment(ModelConfigManager.shared)
        .environmentObject(IAPManager.shared)
        .environmentObject(SoundManager.shared)
}
