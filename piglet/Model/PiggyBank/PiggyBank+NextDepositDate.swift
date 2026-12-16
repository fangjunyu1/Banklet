//
//  PiggyBank+NextDepositDate.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/16.
//

import SwiftUI

// MARK: 计算下一次定期存款时间
extension PiggyBank {
    
    // 计算下一次自动存款时间
    func calculateNextDepositDate(
        after date: Date = Date()
    ) -> Date? {
        
        let calendar = Calendar.current
        
        var components = DateComponents()
        
        if let fixedDepositType = FixedDepositEnum(rawValue: fixedDepositType) {
            
            switch fixedDepositType {
                
            case .Daily:
                let timeComponents = calendar.dateComponents(
                    [.hour, .minute],
                    from: fixedDepositTime
                )
                
                components.hour = timeComponents.hour
                components.minute = timeComponents.minute
                
            case .Weekly:
                components.weekday = fixedDepositWeekday
                
                // 每周固定在 9:00 存款
                components.hour = 9
                components.minute = 0
                
            case .Monthly:
                components.day = fixedDepositDay
                
                // 每月固定在 9:00 存款
                components.hour = 9
                components.minute = 0
                
            case .Yearly:
                let timeComponents = calendar.dateComponents(
                    [.month, .day],
                    from: fixedDepositTime
                )
                
                components.month = timeComponents.month
                components.day = timeComponents.day
                components.hour = 9
                components.minute = 0
            }
            
            components.second = 0
        } else {
            print("当前定期存款类型有误，无法完成初始化")
        }
        
        return calendar.nextDate(
            after: date,
            matching: components,
            matchingPolicy: .previousTimePreservingSmallerComponents,
            repeatedTimePolicy: .first,
            direction: .forward
        )
    }
}
