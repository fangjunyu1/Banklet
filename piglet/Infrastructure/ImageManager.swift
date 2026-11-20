//
//  ImageManager.swift
//  piglet
//
//  Created by 方君宇 on 2026/11/19.
//

import SwiftUI

struct ImageManager {
    
    // MARK: 获取 iCloud 图片目录
    static func iCloudImagesDirectory() throws -> URL? {
        
        // 获取当前 App 对应的 iCloud 容器（iCloud Container）的本地文件系统 URL
        guard let containerURL = FileManager.default.url(
            forUbiquityContainerIdentifier: nil
        ) else {
            return nil
        }
        
        let documentsURL = containerURL.appendingPathComponent(
            "Documents",
            isDirectory: true
        )
        
        let imagesURL = documentsURL.appendingPathComponent(
            "Images",
            isDirectory: true
        )
        
        if !FileManager.default.fileExists(atPath: imagesURL.path) {
            try FileManager.default.createDirectory(
                at: imagesURL,
                withIntermediateDirectories: true
            )
        }
        
        return imagesURL
    }
    
    // MARK: 判断图片来源
    static func imageSource(
        for filename: String
    ) -> BackgroundImageSource {
        
        if filename.hasPrefix("asset:") {
            return .asset
        }
        
        return .custom
    }
    
    // MARK: 上传图片
    static func saveImage(_ image: UIImage) throws -> String {
        
        let filename = "\(UUID().uuidString).jpg"
        
        // 获取 iCloud 图片目录
        guard let imagesURL = try iCloudImagesDirectory() else {
            throw ImageError.directoryUnavailable
        }
        
        let fileURL = imagesURL.appendingPathComponent(filename)
        
        // 转换图片数据
        guard let data = image.jpegData(compressionQuality: 0.9) else {
            throw ImageError.imageConversionFailed
        }
        
        // 保存图片
        try data.write(to: fileURL, options: .atomic)
        
        return "custom:\(filename)"
    }
    
    // MARK: 获取图片
    static func loadImage(filename: String) async throws -> UIImage? {
        
        // 1、根据图片命名判断是否属于 Asset 资源库
        // 如果图片名称前缀不包含 asset:，进入下一步
        // 如果包含 asset:，则通过 UIImage 获取图片
        guard !filename.hasPrefix("asset:") else {
            let name = String(filename.dropFirst(6))
            return UIImage(named: name)
        }
        
        let name = String(filename.dropFirst(7))
        
        guard let imagesURL = try iCloudImagesDirectory() else {
            throw ImageError.directoryUnavailable
        }
        
        // 如果图片不在 Assets 中，可能存在 iCloud Documents 中
        let fileURL = imagesURL.appendingPathComponent(name)
        
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw ImageError.imageExistsFailed
        }
        
        // 用于保存读取到的图片数据
        let imageData = try Data(contentsOf: fileURL)
        
        // 转换为 UIImage
        return UIImage(data: imageData)
    }
    
    // MARK: 删除图片
    static func deleteImage(
        filename: String,
        piggyBank: PiggyBank?
    ) throws {
        
        // 内置图片不需要删除文件
        guard filename.hasPrefix("custom:") else {
            return
        }
        
        let name = String(filename.dropFirst(7))
        
        // 获取 iCloud 图片目录
        guard let imagesURL = try iCloudImagesDirectory() else {
            throw ImageError.directoryUnavailable
        }
        
        let fileURL = imagesURL.appendingPathComponent(name)
        
        // 删除 iCloud 文件
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        
        // 检查图片名称是否在自定义图标或者背景图片中
        // 如果在自定义图标中，移除自定义图标
        if piggyBank?.customImageFilename == filename {
            piggyBank?.customImageFilename = nil
        }
        
        // 如果在背景图片数组中，删除背景图片中对于的内容
        piggyBank?.backgroundImageNames.removeAll { $0 == filename }
        
    }
    
    // 检查图片是否存在
    //    static func imageExists(filename: String) -> Bool {
    //
    //    }
}


// Assets 内置图片    asset:bg_car_1
// Assets 内置图片    asset:bg_car_2
// 用户上传图片        custom:UUID.jpg
// 判断背景图片来源
enum BackgroundImageSource {
    case asset
    case custom
}

enum ImageError: Error {
    case directoryUnavailable
    case imageConversionFailed
    case imageDataFailed
    case imageExistsFailed
}
