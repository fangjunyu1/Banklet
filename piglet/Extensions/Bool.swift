//
//  Bool.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/21.
//

extension Bool: @retroactive Comparable {
    public static func < (lhs: Bool, rhs: Bool) -> Bool {
        !lhs && rhs
    }
}
