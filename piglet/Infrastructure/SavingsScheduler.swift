//
//  SavingsScheduler.swift
//  piglet
//
//  Created by 方君宇 on 2025/12/11.
//

import Foundation
import SwiftData

// 计算下一次定期存钱周期的方法
struct SavingsScheduler {
    
    // 检查所有存钱罐，执行已经到期的自动存款
    @MainActor
    static func processAutoDeposits(context: ModelContext) throws {
        let now = Date()
        var hasChanges = false // 标记是否有数据变更
        
        // 获取所有存钱罐
        let descriptor = FetchDescriptor<PiggyBank>()
        let piggyBanks = try context.fetch(descriptor)
        
        // 遍历每一个存钱罐
        for piggyBank in piggyBanks {
            
            // 1、如果没有启用定期存款或者定期存款为 0，跳过定期存款
            guard piggyBank.isFixedDeposit else {
                print("存钱罐 \(piggyBank.name) 未启用定期存款")
                continue
            }

            // 定期存款为 0 则金额无效，跳过定期存款
            guard piggyBank.fixedDepositAmount > 0 else {
                print("存钱罐 \(piggyBank.name) 定期存款金额无效")
                continue
            }
            
            // 2、获取下一次定期存款时间
            var scheduledDate = piggyBank.nextDepositDate
            
            // 尚未到期，跳过
            guard scheduledDate <= now else {
                continue
            }
            
            print("存钱罐 \(piggyBank.name) 开始执行自动存款，定期存款逻辑：\(piggyBank.fixedDepositType)")
            print("下一次定期存款时间：\(scheduledDate.formatted())")
            
            // 保存当前余额，用于计算连续补执行时的剩余金额
            let currentBalance = piggyBank.currentBalance
            
            // 3、补执行所有已经到期的存款
            while scheduledDate <= now {
                
                // 计算本次实际存入金额
                let depositAmount: Double
                
                // 如果当前存钱罐有目标金额
                if let targetAmount = piggyBank.optionalTargetAmount {
                    
                    // 计算存钱罐的剩余金额：剩余金额 = 目标金额 - 当前金额
                    let remainingAmount = targetAmount - currentBalance
                    
                    // 已经达到目标金额，停止自动存款
                    guard remainingAmount > 0 else {
                        piggyBank.isFixedDeposit = false
                        hasChanges = true
                        break
                    }
                    
                    // 计算存钱罐的存入金额
                    depositAmount = min(
                        piggyBank.fixedDepositAmount,
                        remainingAmount
                    )
                } else {
                    // 没有目标金额，不限制存款金额
                    depositAmount = piggyBank.fixedDepositAmount
                }
                
                // 检查存款金额
                guard depositAmount > 0 else {
                    print("本次存款金额为 0 或负数，停止自动存款")
                    break
                }
                
                // 4、创建存钱记录
                let record = SavingsRecord(
                    amount: depositAmount,
                    date: scheduledDate,
                    saveMoney: true,
                    note: nil,
                    type: .automatic,
                    piggyBank: piggyBank,
                )
                
                // 插入存钱记录
                context.insert(record)
                
                hasChanges = true
                
                print(
                    "存钱罐 \(piggyBank.name) 存入 \(depositAmount)，时间：\(scheduledDate.formatted())"
                )
                
                // 5. 检查是否达到目标金额
                if let targetAmount = piggyBank.optionalTargetAmount,
                   currentBalance >= targetAmount {
                    
                    piggyBank.completionDate = scheduledDate
                    piggyBank.isFixedDeposit = false
                    
                    print("存钱罐 \(piggyBank.name) 已达到目标，关闭自动存款")
                    
                    break
                }
                
                
                // 6. 计算下一次存款时间
                guard let nextDate = piggyBank.calculateNextDepositDate(
                    after: scheduledDate
                ), nextDate > scheduledDate else {
                    
                    print("无法计算有效的下一次存款时间")
                    break
                }
                
                print("计算下一次定期存款时间：\(nextDate.formatted())")
                
                scheduledDate = nextDate
                piggyBank.nextDepositDate = nextDate
            }
        }
        
        // 7、保存数据库
        if hasChanges {
            do {
                try context.save()
                print("所有自动存款处理完毕并保存")
            } catch {
                print("保存失败")
            }
        }
    }
}
