//
//  PiggyBank+Calculate.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/16.
//

import SwiftUI

// MARK: PiggyBank 计算属性
extension PiggyBank {
    
    // MARK: 当前余额
    var currentBalance: Double {
        guard let records else { return 0 }
        
        return records.reduce(0.0) {
            $0 + ($1.saveMoney ? $1.amount : -$1.amount)
        }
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
    
    // MARK: 完成进度
    var progress: Double? {
        guard let targetAmount = effectiveTargetAmount,
              targetAmount > 0  else {
            return nil
        }
        
        // 浮点数误差容忍值
        let tolerance = max(abs(targetAmount), abs(currentBalance), 1) * 1e-12
        
        // 剩余金额
        let remainingAmount = targetAmount - currentBalance
        
        // 判断是否已经完成
        if remainingAmount <= tolerance {
            return 1
        }
        
        return min(max(currentBalance / targetAmount, 0), 1)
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
}
