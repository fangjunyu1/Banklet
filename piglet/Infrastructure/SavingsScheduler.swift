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
    
    @MainActor
    // 检查所有存钱罐，执行已经到期的自动存款
    static func processAutoDeposits(context: ModelContext) throws {
        
        let now = Date()
        var hasChanges = false // 标记是否有数据变更
        
        //  Double 金额误差容限，小于金额误差容限可判断为 0
        let amountTolerance = 0.001
        
        // 1. 获取所有存钱罐
        let descriptor = FetchDescriptor<PiggyBank>()
        let piggyBanks = try context.fetch(descriptor)
        
        // 2. 遍历每一个存钱罐
        for piggyBank in piggyBanks {
            
            // 3. 检查是否启用定期存款
            guard piggyBank.isFixedDeposit,
                  piggyBank.fixedDepositAmount.isFinite,
                  piggyBank.fixedDepositAmount > 0 else {
                continue
            }
            
            // 4. 获取初始余额，后续通过临时变量跟踪自动存款过程中的余额变化
            var currentBalance = piggyBank.currentBalance
            
            guard currentBalance.isFinite else {
                print("存钱罐 \(piggyBank.name) 当前余额无效")
                continue
            }
            
            // 5. 获取目标金额
            let targetAmount = piggyBank.optionalTargetAmount
            
            // 检查目标金额是否有效
            if let targetAmount {
                guard targetAmount.isFinite,
                      targetAmount > 0 else {
                    print("存钱罐 \(piggyBank.name) 目标金额无效")
                    continue
                }
                
                // 检查是否已经达到目标金额
                if currentBalance + amountTolerance >= targetAmount {
                    
                    piggyBank.isFixedDeposit = false
                    piggyBank.nextDepositDate = nil
                    
                    hasChanges = true
                    
                    print("存钱罐 \(piggyBank.name) 已达到目标，关闭自动存款")
                    continue
                }
            }
            
            // 6. 获取下一次定期存款日期
            var scheduledDate: Date
            
            if let nextDate = piggyBank.nextDepositDate {
                scheduledDate = nextDate
            } else {
                // 如果没有下一次存款日期，重新计算
                guard let nextDate = piggyBank.calculateNextDepositDate() else {
                    
                    print("存钱罐 \(piggyBank.name) 无法计算下一次存款日期")
                    continue
                }
                
                piggyBank.nextDepositDate = nextDate
                scheduledDate = nextDate
                
                hasChanges = true
            }
            
            // 尚未到期，跳过
            guard scheduledDate <= now else {
                continue
            }
            
            print("存钱罐 \(piggyBank.name) 开始执行自动存款")
            print("下一次定期存款时间：\(scheduledDate.formatted())")
            
            // 7. 补执行所有已经到期的定期存款
            while scheduledDate <= now {
                
                // 计算本次实际存入金额
                let depositAmount: Double
                
                if let targetAmount {
                    
                    // 计算剩余目标金额
                    let remainingAmount = targetAmount - currentBalance
                    
                    guard remainingAmount.isFinite else {
                        print("存钱罐 \(piggyBank.name) 剩余目标金额无效")
                        break
                    }
                    
                    // 已经达到目标金额
                    guard remainingAmount > amountTolerance else {
                        piggyBank.isFixedDeposit = false
                        piggyBank.nextDepositDate = nil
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
                
                // 检查本次存款金额
                guard depositAmount.isFinite,
                      depositAmount > 0 else {
                    print("存钱罐 \(piggyBank.name) 本次存款金额无效")
                    break
                }
                
                // 8. 执行自动存款
                let status = piggyBank.deposit(
                    amount: depositAmount,
                    context: context,
                    date: scheduledDate,
                    type: .automatic
                )
                
                // 检查存款结果
                guard case .withdrawn(let actualAmount) = status,
                      actualAmount.isFinite,
                      actualAmount > 0 else {
                    print("存钱罐 \(piggyBank.name) 自动存款失败，停止处理")
                    break
                }
                
                // 更新本地余额
                currentBalance += actualAmount
                hasChanges = true
                
                print(
                    "存钱罐 \(piggyBank.name) 存入 \(actualAmount)，时间：\(scheduledDate.formatted())"
                )
                
                // 9. 检查是否达到目标金额
                if let targetAmount,
                   currentBalance + amountTolerance >= targetAmount {
                    
                    // 如果尚未记录完成日期，则更新完成日期
                    if piggyBank.optionalCompletionDate == nil {
                        piggyBank.optionalCompletionDate = scheduledDate
                    }
                    
                    // 关闭定期存款并清空下一次存款日期
                    piggyBank.isFixedDeposit = false
                    piggyBank.nextDepositDate = nil
                    
                    hasChanges = true
                    
                    print("存钱罐 \(piggyBank.name) 已达到目标，关闭自动存款")
                    break
                }
                
                // 10. 计算下一次存款时间
                guard let nextDate = piggyBank.calculateNextDepositDate(
                    after: scheduledDate
                ), nextDate > scheduledDate else {
                    
                    print("存钱罐 \(piggyBank.name) 无法计算有效的下一次存款时间，关闭定期存款")
                    piggyBank.isFixedDeposit = false
                    piggyBank.nextDepositDate = nil
                    
                    hasChanges = true
                    break
                }
                
                // 10. 更新下一次存款时间
                scheduledDate = nextDate
                piggyBank.nextDepositDate = nextDate
                
                print("计算下一次定期存款时间：\(nextDate.formatted())")
            }
        }
        
        // 11. 保存数据库
        if hasChanges {
            try context.save()
            print("所有自动存款处理完毕并保存")
        }
    }
}
