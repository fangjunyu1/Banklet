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
        records?.reduce(0.0) {
            $0 + ($1.saveMoney ? $1.amount : -$1.amount)
        } ?? 0
    }
    
    // MARK: 完成进度
    var progress: Double? {
        guard let targetAmount = effectiveTargetAmount,
              targetAmount > 0  else {
            return nil
        }
        
        print("currentBalance: \(currentBalance), targetAmount: \(targetAmount)")
        print("max(currentBalance / targetAmount, 0): \(max(currentBalance / targetAmount, 0))")
        let progressTmp = min(max(currentBalance / targetAmount, 0), 1)
        
        print("当前进度:\(progressTmp)")
        return progressTmp
    }
    
    // 完成进度（状态）
    var progressStatus: ProgressStatusTab {
        progress == 1 ? .done : .active
    }
    
    // 完成进度（字符串），示例： 10%
    var progressText: String? {  // 当前进度的String文本
        progress?.formatted(.percent.precision(.fractionLength(0...1))) ?? ""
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
    
    // 图标视图
    @ViewBuilder
    var iconImageView: some View {
        if let customImageFileName {
            AsyncOutlinedImageView(
                filename: customImageFileName
            )
        }
    }
}
