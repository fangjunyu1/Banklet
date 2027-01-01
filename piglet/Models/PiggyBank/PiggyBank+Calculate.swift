//
//  PiggyBank+Calculate.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/16.
//

import SwiftUI
import SwiftData

// MARK: PiggyBank 计算属性
extension PiggyBank {
    
    // MARK: 当前余额
    var currentBalance: Double {
        guard let records else { return 0 }
        
        let balance = records.reduce(0.0) {
            $0 + ($1.saveMoney ? $1.amount : -$1.amount)
        }
        
        return abs(balance) < 0.005 ? 0 : balance
    }
    
    // MARK: 当前余额
    var currentBalanceText: String {
        let rawBalance = currentBalance
        let balance = abs(rawBalance) < 0.005 ? 0 : rawBalance
        
        return Currency.currencySymbol
        + " "
        + balance.formattedWithTwoDecimalPlaces()
    }
    
    // MARK: 剩余金额
    var remainingAmount: Double? {
        guard let target = effectiveTargetAmount,
              target > 0 else {
            return nil
        }
        
        return max(target - currentBalance, 0)
    }
    
    // MARK: 完成进度变量
    var progress: Double? {
        calculateProgress(balance: currentBalance)
    }
    
    // MARK: 完成进度方法
    func calculateProgress(balance: Double) -> Double? {
        // 获取目标金额
        guard let targetAmount = effectiveTargetAmount,
              targetAmount > 0 else {
            return nil
        }
        // 计算 Double 金额误差
        let tolerance = max(
            abs(targetAmount),
            abs(balance),
            1
        ) * 1e-12
        
        // 计算剩余金额
        let remaining = targetAmount - balance
        
        // 如果剩余金额小于误差，标识完成存钱罐
        if remaining <= tolerance {
            return 1
        }
        
        // 返回存钱罐当前进度
        return min(max(balance / targetAmount, 0), 1)
    }
    // 完成进度（状态）
    var progressStatus: ProgressStatusTab {
        progress == 1 ? .done : .active
    }
    
    // MARK: 是否完成
    var isCompleted: Bool {
        progress == 1
    }
    
    // 完成进度（字符串），示例： 10%
    func progressText(for progress: Double) -> String {
        progress.formatted(.percent.precision(.fractionLength(0...1)))
    }
    
    // 计算初始金额
    var effectiveInitialAmount: Double? {
        if dataVersion >= 2 {
            return nil
        }
        
        return initialAmount
    }
    
    // MARK: 目标金额(兼容版本 1)
    var effectiveTargetAmount: Double? {
        if dataVersion >= 2 {
            return optionalTargetAmount
        }
        
        return targetAmount
    }
    
    // 目标金额（字符串），示例： $100.0
    var targetAmountText: String? {  // 目标金额的String文本
        guard let effectiveTargetAmount = effectiveTargetAmount else {
            return nil
        }
        
        return Currency.currencySymbol
        + " "
        + effectiveTargetAmount.formattedWithTwoDecimalPlaces()
    }
    
    // 定期存款金额（字符串），示例： $100.0
    var fixedDepositAmountText: String {  // 目标金额的String文本
        return Currency.currencySymbol
        + " "
        + fixedDepositAmount.formattedWithTwoDecimalPlaces()
    }
    
    // 距离目标还差
    //    var difference: Double {
    //        let differenceNum = targetAmount - amount
    //        return max(targetAmount - amount, 0)
    //    }
    
    
    // 获取贴纸图片
    var getImg: String {
        IconList.getTextureName(name: icon)
    }
    
    // 排序用的置顶权重，置顶为 1，未置顶为 0
    var pinnedSortOrder: Int {
        isPinned ? 1 : 0
    }
    
    // 带描边的图标
    @ViewBuilder
    var iconImageView: some View {
        if let customImageFileName {
            // 显示自定义图片
            AsyncOutlinedImageView(
                filename: customImageFileName
            )
        } else {
            // 显示默认图标
            OutlinedImageView(
                name: getImg
            )
        }
    }
    
    // 普通图标
    @ViewBuilder
    var normalIconImageView: some View {
        if let customImageFileName {
            // 显示自定义图片
            AsyncImageView(
                filename: customImageFileName
            )
        } else {
            // 显示默认图标
            Image(getImg)
                .resizable()
                .scaledToFit()
        }
    }
    
    // 全部存入金额
    var totalDeposited: Double {
        guard let records = records else {
            return 0
        }
        return records
            .filter { $0.saveMoney }
            .reduce(0) { $0 + $1.amount }
    }
    
    // 全部取出金额
    var totalWithdrawn: Double {
        guard let records = records else {
            return 0
        }
        return records
            .filter { !$0.saveMoney }
            .reduce(0) { $0 + $1.amount }
    }
    
    // MARK: 统计数据
    func calculateStatistics() -> PiggyBankStatistics {
        
        var result = PiggyBankStatistics()
        
        guard let records else {
            return result
        }
        
        result.recordCount = records.count
        
        // 遍历存取记录
        for record in records {
            // 如果是存入金额
            if record.saveMoney {
                // 新增累计存款
                result.totalDeposited += record.amount
                // 更新当前余额
                result.currentBalance += record.amount
                // 更新存入金额次数
                result.depositCount += 1
            } else {
                // 新增累计存款
                result.totalWithdrawn += record.amount
                // 更新当前余额
                result.currentBalance -= record.amount
                // 更新取出金额次数
                result.withdrawalCount += 1
            }
        }
        
        // 修复浮点数精度问题
        if abs(result.currentBalance) < 0.005 {
            result.currentBalance = 0
        }
        
        return result
    }
}

struct PiggyBankStatistics {
    // 当前余额
    var currentBalance: Double = 0
    // 累计存款
    var totalDeposited: Double = 0
    // 累计取款
    var totalWithdrawn: Double = 0
    // 存取记录次数
    var recordCount: Int = 0
    // 存入记录次数
    var depositCount: Int = 0
    // 取出记录次数
    var withdrawalCount: Int = 0
}


// 存钱罐条目
struct PiggyBankItem: Identifiable {
    var id: PersistentIdentifier {
        piggyBank.persistentModelID
    }
    let piggyBank: PiggyBank
    let statistics: PiggyBankStatistics
    let progress: Double?
}
