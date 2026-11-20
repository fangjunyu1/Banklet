//
//  ImageManager.swift
//  piglet
//
//  Created by 方君宇 on 2026/11/19.
//

import SwiftUI

struct ImageManager {
    
    // 获取 iCloud 图片目录
    static func imagesDirectory() throws -> URL? {
        
        // 获取当前 App 对应的 iCloud 容器（iCloud Container）的本地文件系统 URL
        guard let containerURL = FileManager.default.url(
            forUbiquityContainerIdentifier: nil
        ) else {
            return nil
        }
        
        //
        let documentsURL = containerURL.appendingPathComponent("Documents", isDirectory: true)
        return URL(string: "")!
    }
    
    // 保存自定义图标
    static func saveIcon(_ data: Data) throws -> String {
        ""
    }
    
    // 保存自定义背景
    static func saveBackground(_ data: Data) throws -> String {
        ""
    }

    // 获取图片
    static func loadImage(filename: String) async throws -> UIImage {
        UIImage()
    }

    // 删除图片
    static func deleteImage(filename: String) throws {
        
    }

    // 检查图片是否存在
    static func imageExists(filename: String) -> Bool {
        true
    }
}
