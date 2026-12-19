//
//  PiggyBank+PreviewData.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/16.
//

import SwiftUI
import SwiftData

// MARK: PiggyBank 静态预览数据
extension PiggyBank {
    
    @MainActor
    static var preview: ModelContainer {
        do {
            let container = try ModelContainer(
                for: PiggyBank.self, SavingsRecord.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            let context = container.mainContext
            for piggyBank in PiggyBanks {
                context.insert(piggyBank)
                // 如果需要，手动插入 SavingsRecord
                let records = [
                    SavingsRecord(amount: 100,saveMoney: true, piggyBank:piggyBank),
                    SavingsRecord(amount: 200,saveMoney: false, piggyBank:piggyBank),
                    SavingsRecord(amount: 300,saveMoney: true, note: "fangjunyu.com", piggyBank:piggyBank),
                    SavingsRecord(amount: 400, date: Date().addingTimeInterval(-864000), saveMoney: false, piggyBank:piggyBank),
                    SavingsRecord(amount: 500, date: Date().addingTimeInterval(-864000), saveMoney: true, piggyBank:piggyBank),
                    SavingsRecord(amount: 600, date: Date().addingTimeInterval(-864000), saveMoney: false, note: "fangjunyu.com", piggyBank:piggyBank),
                    SavingsRecord(amount: 700, date: Date().addingTimeInterval(-8640000), saveMoney: true, piggyBank:piggyBank),
                    SavingsRecord(amount: 800, date: Date().addingTimeInterval(-8640000), saveMoney: false, piggyBank:piggyBank),
                    SavingsRecord(amount: 900, date: Date().addingTimeInterval(-8640000), saveMoney: true, note: "fangjunyu.com", piggyBank:piggyBank)
                ]
                for record in records {
                    piggyBank.records?.append(record) // 通过关系自动管理
                }
            }
            try context.save()
            return container
        } catch {
            fatalError("Failed to create preview ModelContainer: \(error)")
        }
    }
    
    
    static var PiggyBanks: [PiggyBank] {
        
        let now = Date()
        
        // 1. 奔驰车
        let piggyBank1 = PiggyBank(
            isPinned: true,
            name: "奔驰车",
            icon: "car",
            optionalTargetAmount: 400_000,
            creationDate: now.addingTimeInterval(-86400 * 180),
            optionalExpirationDate: now.addingTimeInterval(86400 * 365),
            isFixedDeposit: false
        )
        
        // 2. iPhone 15 Pro Max
        let piggyBank2 = PiggyBank(
            name: "iPhone 15 Pro Max",
            icon: "iphone.gen2",
            optionalTargetAmount: 8_999,
            creationDate: now.addingTimeInterval(-86400 * 120),
            optionalExpirationDate: now.addingTimeInterval(86400 * 60)
        )
        
        // 3. 新房子
        let piggyBank3 = PiggyBank(
            name: "新房子",
            icon: "building.2",
            optionalTargetAmount: 800_000,
            creationDate: now.addingTimeInterval(-86400 * 300),
            optionalExpirationDate: now.addingTimeInterval(86400 * 730)
        )
        
        // 4. 大疆无人机
        let piggyBank4 = PiggyBank(
            name: "大疆",
            icon: "drones",
            optionalTargetAmount: 6_000,
            creationDate: now.addingTimeInterval(-86400 * 90)
        )
        
        // 5. Action 4
        let piggyBank5 = PiggyBank(
            name: "Action 4",
            icon: "actioncamera",
            optionalTargetAmount: 2_500,
            creationDate: now.addingTimeInterval(-86400 * 60)
        )
        
        // 6. 未来初音
        let piggyBank6 = PiggyBank(
            name: "未来初音",
            icon: "animefigurines",
            optionalTargetAmount: 3_000,
            creationDate: now.addingTimeInterval(-86400 * 45)
        )
        
        // 7. 游艇
        let piggyBank7 = PiggyBank(
            name: "游艇",
            icon: "boat",
            optionalTargetAmount: 1_000_000,
            creationDate: now.addingTimeInterval(-86400 * 200)
        )
        
        // 8. 天鹅洗衣机
        let piggyBank8 = PiggyBank(
            name: "天鹅洗衣机",
            icon: "washingmachine",
            optionalTargetAmount: 3_500,
            creationDate: now.addingTimeInterval(-86400 * 30)
        )
        
        // 9. 奔驰房车
        let piggyBank9 = PiggyBank(
            name: "奔驰房车",
            icon: "rv",
            optionalTargetAmount: 300_000,
            creationDate: now.addingTimeInterval(-86400 * 150)
        )
        
        // 10. 捷安特
        let piggyBank10 = PiggyBank(
            name: "捷安特",
            icon: "bicycle",
            optionalTargetAmount: 8_000,
            creationDate: now.addingTimeInterval(-86400 * 80)
        )
        
        // 11. 新房
        let piggyBank11 = PiggyBank(
            name: "新房",
            icon: "apartment",
            optionalTargetAmount: 1_500_000,
            creationDate: now.addingTimeInterval(-86400 * 250)
        )
        
        // 12. 爬山
        let piggyBank12 = PiggyBank(
            name: "爬山",
            icon: "mountain",
            optionalTargetAmount: 5_000,
            creationDate: now.addingTimeInterval(-86400 * 20)
        )
        
        // 13. 边牧
        let piggyBank13 = PiggyBank(
            name: "边牧",
            icon: "dog",
            optionalTargetAmount: 8_000,
            creationDate: now.addingTimeInterval(-86400 * 100)
        )
        
        return [
            piggyBank1,
            piggyBank2,
            piggyBank3,
            piggyBank4,
            piggyBank5,
            piggyBank6,
            piggyBank7,
            piggyBank8,
            piggyBank9,
            piggyBank10,
            piggyBank11,
            piggyBank12,
            piggyBank13
        ]
    }
}
