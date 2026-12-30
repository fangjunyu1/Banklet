//
//  PiggyBank+Transaction.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/16.
//

import SwiftUI
import SwiftData

// MARK: PiggyBank 存款和取款代码逻辑
enum AccessStatus {
    case invalidAmount  // 金额失效
    case insufficientCurrentBalance // 当前金额不足
    case piggyBankFull  // 存钱罐已存满
    case deposited(actualAmount: Double)  // 存入成功
    case withdrawn(actualAmount: Double) // 取出成功
}

extension PiggyBank {
    
    // 存款
    @MainActor
    func deposit(
        amount: Double,
        context: ModelContext,
        date: Date = Date(),
        note: String? = nil,
        type: SavingsRecordType = .manual
    ) -> AccessStatus {
        
        print("进入 deposit 方法")
        
        // 1、检查存款金额是否正常
        guard amount.isFinite, amount > 0 else {
            print("存款金额无效")
            return AccessStatus.invalidAmount
        }
        
        // 2. 计算实际存款金额
        let actualAmount: Double
        if let target = effectiveTargetAmount {
            
            // 剩余可存入金额
            let depositableAmount = target - currentBalance
            
            // 浮点数误差容忍值
            let tolerance = max(abs(target), abs(currentBalance), 1) * 1e-12
            
            // 检查是否已经存满
            guard depositableAmount > tolerance else {
                print("当前存钱罐已存满")
                return .piggyBankFull
            }
            
            actualAmount = min(depositableAmount, amount)            
        } else {
            actualAmount = amount
        }
        
        print("创建存钱记录")
        
        // 2、创建存钱记录
        let record = SavingsRecord(
            amount: actualAmount,
            date: date,
            saveMoney: true,
            note: note,
            type: type,
            piggyBank: self
        )
        
        // 3、存钱记录插入上下文
        context.insert(record)
        
        // 4、手动触发 PiggyBank 的视图刷新
        // 否则，不会更新对于传入的 PiggyBank 视图的对象属性。
        var records = self.records ?? []
        records.append(record)
        self.records = records
        
        print("成功存款：\(actualAmount)")
        
        // 5. 检查是否达到目标金额
        if let targetAmount = optionalTargetAmount,
           currentBalance >= targetAmount,
           optionalCompletionDate == nil {
            optionalCompletionDate = date
            print("存钱罐 \(name) 已达到目标")
            return .piggyBankFull
        }
        
        return .deposited(actualAmount: actualAmount)
    }
    
    // 取款
    @MainActor
    func withdraw(
        amount: Double,
        context: ModelContext,
        date: Date = Date(),
        note: String? = nil
    ) -> AccessStatus {
        
        // 1. 检查存款金额是否正常
        guard amount.isFinite, amount > 0 else {
            print("取款金额无效")
            return .invalidAmount
        }
        
        // 2. 获取当前余额
        let balance = self.currentBalance
        
        // 3. 检查负债模式
        let isDebtModel = AppStorageManager.shared.isDebtModel
        
        // 4. 计算实际取款金额
        let actualAmount: Double
        
        // 检查是否允许负债
        // 如果不允许负债，检测当前余额是否大于 0
        if isDebtModel {
            // 允许负债，按照用户输入金额取款
            actualAmount = amount
        } else {
            // 不允许负债，余额必须大于 0
            guard balance > 0 else {
                print("当前余额不足")
                return .insufficientCurrentBalance
            }
            
            // 实际取款金额不能超过当前余额
            actualAmount = min(amount, balance)
        }
        
        // 5. 检查实际取款金额
        guard actualAmount.isFinite, actualAmount > 0 else {
            print("实际取款金额无效")
            return .invalidAmount
        }
        
        // 6. 创建取款记录
        let record = SavingsRecord(
            amount: actualAmount,
            date: date,
            saveMoney: false,
            note: note,
            type: .manual,
            piggyBank: self
        )
        
        // 7. 插入取款记录
        context.insert(record)
        
        // 8、手动触发 PiggyBank 的视图刷新
        // 否则，不会更新对于传入的 PiggyBank 视图的对象属性。
        var records = self.records ?? []
        records.append(record)
        self.records = records
        
        print("成功取款：\(actualAmount)")
        
        // 9. 检查是否是否目标金额
        if let targetAmount = optionalTargetAmount,
           currentBalance < targetAmount,
           optionalCompletionDate != nil
        {
            optionalCompletionDate = nil
            print("存钱罐 \(name) 当前不是满的，将完成时间置空")
        }
        
        return .withdrawn(actualAmount: actualAmount)
    }
}
