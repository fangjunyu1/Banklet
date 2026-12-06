//
//  ImageManager.swift
//  piglet
//
//  Created by 方君宇 on 2026/11/19.
//

import SwiftUI

struct ImageManager {
    
    // MARK: 图片内存缓存
    
    private static let imageCache = NSCache<NSString, UIImage>()
    
    // MARK: 获取内存缓存图片
    
    static func cachedImage(for filename: String) -> UIImage? {
        imageCache.object(forKey: filename as NSString)
    }
    
    // MARK: 保存内存缓存图片
    
    static func cacheImage(
        _ image: UIImage,
        for filename: String
    ) {
        imageCache.setObject(
            image,
            forKey: filename as NSString
        )
    }
    
    // MARK: 移除内存缓存图片
    
    private static func removeCachedImage(for filename: String) {
        imageCache.removeObject(forKey: filename as NSString)
    }
    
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
        
        let filename = "\(UUID().uuidString).png"
        
        // 获取 iCloud 图片目录
        guard let imagesURL = try iCloudImagesDirectory() else {
            throw ImageError.directoryUnavailable
        }
        
        let fileURL = imagesURL.appendingPathComponent(filename)
        
        // 转换图片数据
        guard let data = image.pngData()  else {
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
        
        // 2. 检查内存缓存
        if let image = cachedImage(for: filename) {
            return image
        }
        
        // 3. 获取本地缓存目录
        let cacheURL = try cachedImagesDirectory()
            .appendingPathComponent(
                String(filename.dropFirst(7))
            )
        
        // 4. 检查本地磁盘缓存
        if FileManager.default.fileExists(
            atPath: cacheURL.path
        ) {
            if let image = UIImage(contentsOfFile: cacheURL.path) {
                // 将图片同步保存到 NSCache 中
                cacheImage(image, for: filename)
                return image
            }
        }
        
        // 5. 从 iCloud 获取原始图片
        guard let imagesURL = try iCloudImagesDirectory() else {
            throw ImageError.directoryUnavailable
        }
        
        let name = String(filename.dropFirst(7))
        
        let fileURL = imagesURL.appendingPathComponent(name)
        
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw ImageError.imageExistsFailed
        }
        
        // 通知系统下载 iCloud 文件
        try FileManager.default.startDownloadingUbiquitousItem(
            at: fileURL
        )
        
        // 读取图片数据
        let imageData = try Data(contentsOf: fileURL)
        
        guard let image = UIImage(data: imageData) else {
            throw ImageError.imageConversionFailed
        }
        
        // 6. 保存到本地磁盘缓存
        try imageData.write(
            to: cacheURL,
            options: .atomic
        )
        
        // 7. 保存到内存缓存
        cacheImage(image, for: filename)
        
        return image
    }
    
    // MARK: 删除图片
    static func deleteImage(
        filename: String,
        piggyBank: PiggyBank? = nil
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
        if piggyBank?.customImageFileName == filename {
            piggyBank?.customImageFileName = nil
        }
        
        // 如果在背景图片数组中，删除背景图片中对于的内容
        piggyBank?.displayImageFileList.removeAll { $0 == filename }
        
    }
    
    // MARK: 删除存钱罐的全部图片
    static func deleteAllImage(
        piggyBank: PiggyBank
    ) throws {
        
        // 获取存钱罐的全部图片名称
        let images = (piggyBank.displayImageFileList)
        + [piggyBank.customImageFileName ?? ""]
        
        // 筛选用户上传的图片，并去重
        let customImages = Set(
            images.filter { $0.hasPrefix("custom:") }
        )
        
        // 如果没有自定义图片，直接退出
        guard !customImages.isEmpty else {
            return
        }
        
        // 获取 iCloud 图片目录
        guard let imagesURL = try iCloudImagesDirectory() else {
            throw ImageError.directoryUnavailable
        }
        
        // 删除 iCloud 文件
        for filename in customImages {
            let name = String(filename.dropFirst(7))
            let fileURL = imagesURL.appendingPathComponent(name)
            
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }
        }
        
        // 清空存钱罐中的图片引用
        piggyBank.customImageFileName = nil
        piggyBank.displayImageFileList.removeAll()
        
        print("删除 \(piggyBank.name) 在 FileManager 中的所有图片")
    }
    
    // MARK: 获取本地图片缓存目录
    
    static func cachedImagesDirectory() throws -> URL {
        
        // 获取 Caches 目录
        let cachesURL = try FileManager.default.url(
            for: .cachesDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        
        // Images 目录
        let imagesURL = cachesURL.appendingPathComponent(
            "Images",
            isDirectory: true
        )
        
        // 如果目录不存在则创建
        if !FileManager.default.fileExists(atPath: imagesURL.path) {
            try FileManager.default.createDirectory(
                at: imagesURL,
                withIntermediateDirectories: true
            )
        }
        
        return imagesURL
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
