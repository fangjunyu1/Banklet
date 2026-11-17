//
//  PiggyBankData.swift
//  piglet
//
//  Created by 方君宇 on 2025/1/2.
//
//  临时的PiggyBank变量

import SwiftUI

struct PiggyBankData {
    var dataVersion: Int = 2    // 新字段：数据版本，默认为 2
    var name: String = ""  // 存钱罐名称
    var icon:String = "piggybank"   // 图标名称
    var optionalTargetAmount: Double?  // 目标金额
    var creationDate: Date = Date()    // 创建日期
    var optionalExpirationDate: Date? = nil    // 截止日期
    var isFixedDeposit:Bool = false   // 是否设置定额存款
    var fixedDepositType: FixedDepositEnum = FixedDepositEnum.Daily  //  定期存款类型
    var fixedDepositAmount: Double?   // 定期金额
    var fixedDepositWeekday: Int = 1    // 定期存款-周几（1表示日，1表示一，范围1-7）
    var fixedDepositDay: Int = 1    // 定期存款-每月（1-31）
    var fixedDepositTime: Date = Date() // 定期存款-每天时分 / 每年月日
    var optionalCompletionDate: Date? = nil // 完成日期，当存起罐满的时候，更新完成时间
}

extension PiggyBankData {

    // 获取贴纸图片
    var getImg: String {
        IconList.getTextureName(name: icon)
    }
    
    // 初始定期存款时间
    var nextDepositDate: Date {
//        SavingsScheduler.calculateNextDate(
//            type: fixedDepositType,
//            lastDate: fixedDepositTime,
//            weekday: fixedDepositWeekday,
//            day: fixedDepositDay
//        )
        return Date()
    }
}
