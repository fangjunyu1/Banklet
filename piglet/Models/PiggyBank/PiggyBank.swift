//
//  PiggyBank.swift
//  piglet
//
//  Created by 方君宇 on 2025/1/2.
//

import SwiftData
import SwiftUI

@Model
class PiggyBank {
    // 数据版本
    // 数据版本 1：使用 amount、initialAmount、targetAmount
    // 数据版本 2：使用 SavingsRecord 计算余额，使用 optionalTargetAmount
    var dataVersion: Int = 1
    
    var isPrimary: Bool = false // 旧字段：暂时保留，后续不再用于列表管理
    var isPinned: Bool = false  // 新字段：是否置顶
    var name: String = "" // 存钱罐名称
    var icon: String = "piggybank"   // 图标名称
    
    // 新字段，数据版本 2
    var optionalTargetAmount: Double? = nil // 目标金额
    
    var creationDate: Date = Date()    // 创建日期
    
    // 新字段，数据版本 1
    var optionalExpirationDate: Date? = nil // 使用截止日期
    
    var isFixedDeposit: Bool = false  // 定期存款
    var fixedDepositType: String = FixedDepositEnum.Daily.rawValue   //  定期存款类型
    var fixedDepositAmount: Double = 0.0    // 定期存款金额
    var nextDepositDate: Date? = nil  // 最近一次定期存款日期
    var fixedDepositWeekday: Int = 1    // 定期存款-周几（1表示日，1表示一，范围1-7）
    var fixedDepositDay: Int = 1     // 定期存款-每月（1-31）
    var fixedDepositTime: Date = Date() // 定期存款-每天时分、每年月日
    
    // 新字段，数据版本 2
    var optionalCompletionDate: Date? = nil   // 完成日期
    var sortOrder: Int = 0  // 排序字段
    var customImageFileName: String? = nil  // 自定义愿望图片的文件名
    var displayImageFileList: [String] = [] // 自定义展示图片的文件名
    var bankType: String = PiggyBankType.normal.rawValue    // 存钱罐类型
    
    // MARK: 旧字段（废弃），仅数据版本 1 使用
    var amount: Double = 0   // 存钱罐金额
    var initialAmount: Double = 0 // 初始化金额，仅首次标记，用于后续展示
    var targetAmount: Double = 1  // 目标金额
    var expirationDate: Date = Date()     // 截止日期
    var isExpirationDateEnabled: Bool = false   // 是否设置截止日期,true为设置了截止日期
    var completionDate: Date = Date()    // 完成日期，当存起罐满的时候，更新完成时间
    
    /// 与存钱记录的关系
    @Relationship(deleteRule: .cascade,inverse: \SavingsRecord.piggyBank)
    var records: [SavingsRecord]?
    
    init(
        dataVersion: Int = 2,   // 数据版本
        isPinned: Bool = false, // 是否置顶
        name: String = "", // 存钱罐名称
        icon: String = "piggybank", // 图标名称
        optionalTargetAmount: Double? = nil,    // 目标金额
        creationDate: Date = Date(),    // 创建日期
        optionalExpirationDate: Date? = nil,    // 截止日期
        isFixedDeposit:Bool = false,    // 启用定期存款
        fixedDepositType:FixedDepositEnum = FixedDepositEnum.Daily,  // 定期存款类型
        fixedDepositAmount: Double = 0.0,   // 定期存款金额
        nextDepositDate: Date? = nil,     // 下一次定期存款时间
        fixedDepositWeekday: Int = 1,   // 定期存款-周（1-7）
        fixedDepositDay: Int = 1,   // 定期存款-日（1-31）
        fixedDepositTime: Date = Date(),    // 定期存款-每天/每年
        optionalCompletionDate: Date? = nil,  // 完成日期
        sortOrder: Int = 0, // 排序字段
        customImageFileName: String? = nil, // 自定义愿望图片的文件名
        displayImageFileList: [String] = [], // 自定义展示图片的文件名
        bankType: PiggyBankType = PiggyBankType.normal   // 存钱罐类型
    ) {
        self.dataVersion = dataVersion  // 数据版本
        self.isPinned = isPinned    // 是否置顶
        self.name = name    // 存钱罐名称
        self.icon = icon    // 存钱罐图标
        self.optionalTargetAmount = optionalTargetAmount    // 新字段，可选目标金额
        self.creationDate = creationDate    // 创建时间
        self.optionalExpirationDate = optionalExpirationDate    // 新字段，可选截止日期
        self.isFixedDeposit = isFixedDeposit    // 定期存款
        self.fixedDepositType = fixedDepositType.rawValue    // 定期存款类型
        self.fixedDepositAmount = fixedDepositAmount    // 定期存款金额
        self.nextDepositDate = nextDepositDate      //  下一次定期存款时间
        self.fixedDepositWeekday = fixedDepositWeekday     // 定期存款-周（1-7）
        self.fixedDepositDay = fixedDepositDay     // 定期存款-日（1-31）
        self.fixedDepositTime = fixedDepositTime   // 定期存款-每天/每年
        self.optionalCompletionDate = optionalCompletionDate    // 新字段，可选完成日期
        self.sortOrder = sortOrder  // 排序字段
        self.customImageFileName = customImageFileName  // 自定义愿望图片的文件名
        self.displayImageFileList = displayImageFileList  // 自定义展示图片的文件名
        self.bankType = bankType.rawValue    // 存钱罐类型
    }
}

enum FixedDepositEnum: String, CaseIterable, Identifiable {
    var id: String {
        self.rawValue
    }
    case Daily
    case Weekly
    case Monthly
    case Yearly
}

extension FixedDepositEnum {
    var localizedName: String {
        switch self {
        case .Daily:
            String(localized: "Daily")
        case .Weekly:
            String(localized: "Weekly")
        case .Monthly:
            String(localized: "Monthly")
        case .Yearly:
            String(localized: "Yearly")
        }
    }
}

enum PiggyBankType: String, CaseIterable, Identifiable {
    var id: String {
        self.rawValue
    }
    case normal = "normal"          // 普通存钱罐
    case lifeSaving = "lifeSaving"  // 人生存钱罐
    case lifeFund = "lifeFund"      // 生活保障金
}
