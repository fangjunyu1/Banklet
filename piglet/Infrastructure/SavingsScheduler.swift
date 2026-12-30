//
//  SavingsScheduler.swift
//  piglet
//
//  Created by 方君宇 on 2025/12/11.
//

import Foundation
import SwiftData

// MARK: - 定期存款调度器

struct SavingsScheduler {
    
    // 检查所有存钱罐，执行已经到期的自动存款
    @MainActor
    static func processAutoDeposits(context: ModelContext) throws {
        
        let now = Date()
        var hasChanges = false // 标记是否有数据变更
        
        // 1. 获取所有存钱罐
        let descriptor = FetchDescriptor<PiggyBank>()
        let piggyBanks = try context.fetch(descriptor)
        
        // 2. 遍历每一个存钱罐
        for piggyBank in piggyBanks {
            
            // 检查是否启用定期存款
            guard piggyBank.isFixedDeposit else {
//                print("存钱罐 \(piggyBank.name) 未启用定期存款")
                continue
            }
            
            // 检查定期存款金额
            guard piggyBank.fixedDepositAmount.isFinite,
                  piggyBank.fixedDepositAmount > 0 else {
                print("存钱罐 \(piggyBank.name) 定期存款金额无效")
                continue
            }
            
            // 3. 获取下一次定期存款时间
            var scheduledDate = piggyBank.nextDepositDate
            
            // 尚未到期，跳过
            guard scheduledDate <= now else {
                continue
            }
            
            print("存钱罐 \(piggyBank.name) 开始执行自动存款")
            print("下一次定期存款时间：\(scheduledDate.formatted())")
            
            // 获取当前余额
            var currentBalance = piggyBank.currentBalance
            
            // 4. 如果已经达到目标金额，关闭自动存款
            if let targetAmount = piggyBank.optionalTargetAmount,
               targetAmount.isFinite,
               currentBalance >= targetAmount {
                
                piggyBank.isFixedDeposit = false
                hasChanges = true
                
                print("存钱罐 \(piggyBank.name) 已达到目标，关闭自动存款")
                continue
            }
            
            // 5. 补执行所有已经到期的存款
            while scheduledDate <= now {
                
                // 计算本次实际存入金额
                let depositAmount: Double
                
                // 如果当前存钱罐有目标金额
                if let targetAmount = piggyBank.optionalTargetAmount {
                    
                    // 计算剩余目标金额：剩余金额 = 目标金额 - 当前金额
                    let remainingAmount = targetAmount - currentBalance
                    
                    // 已经达到目标金额，停止自动存款
                    guard remainingAmount > 0 else {
                        piggyBank.isFixedDeposit = false
                        hasChanges = true
                        break
                    }
                    
                    // 本次存款不能超过剩余目标金额
                    depositAmount = min(
                        piggyBank.fixedDepositAmount,
                        remainingAmount
                    )
                } else {
                    // 没有目标金额，不限制存款金额
                    depositAmount = piggyBank.fixedDepositAmount
                }
                
                // 6. 执行自动存款
                let status = piggyBank.deposit(
                    amount: depositAmount,
                    context: context,
                    date: scheduledDate,
                    type: .automatic
                )
                
                // 检查存款结果
                switch status {
                    
                case .withdrawn(let actualAmount):
                    // 更新本地余额
                    currentBalance += actualAmount
                    
                    hasChanges = true
                    
                    print(
                        "存钱罐 \(piggyBank.name) 存入 \(actualAmount)，时间：\(scheduledDate.formatted())"
                    )
                    
                case .invalidAmount:
                    print("自动存款失败：存款金额无效")
                    break
                    
                case .insufficientCurrentBalance:
                    print("自动存款失败：当前余额不足")
                    break
                case .piggyBankFull:
                    print("自动存款失败：存款金额已满")
                    break
                    
                case .deposited(_):
                    print("自动存款失败：当前为取出金额")
                    break
                }
                
                // 7. 检查是否达到目标金额
                if let targetAmount = piggyBank.optionalTargetAmount,
                   currentBalance >= targetAmount {

                    // 如果尚未记录完成日期，则更新完成日期
                    if piggyBank.optionalCompletionDate == nil {
                        piggyBank.optionalCompletionDate = scheduledDate
                        print("存钱罐 \(piggyBank.name) 已达到目标，更新完成日期")
                    }

                    // 关闭定期存款
                    if piggyBank.isFixedDeposit {
                        piggyBank.isFixedDeposit = false
                        print("存钱罐 \(piggyBank.name) 已达到目标，关闭自动存款")
                    }

                    hasChanges = true
                    break
                }
                
                // 8. 计算下一次存款时间
                guard let nextDate = piggyBank.calculateNextDepositDate(
                    after: scheduledDate
                ), nextDate > scheduledDate else {
                    print("无法计算有效的下一次存款时间,关闭定期存款")
                    // 避免下次启动时重复执行当前周期
                    piggyBank.isFixedDeposit = false
                    hasChanges = true
                    break
                }
                
                print("计算下一次定期存款时间：\(nextDate.formatted())")
                
                // 更新下一次存款时间
                scheduledDate = nextDate
                piggyBank.nextDepositDate = nextDate
            }
        }
        
        // 9. 保存数据库
        if hasChanges {
            try context.save()
            print("所有自动存款处理完毕并保存")
        }
    }
}
