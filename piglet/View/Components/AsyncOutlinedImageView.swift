//
//  AsyncOutlinedImageView.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/5.
//
//  封装显示 FileManager iCloud 文件夹的图标视图
//

import SwiftUI
import UIKit

enum ImageLoadingState {
    case loading
    case loaded(UIImage)
    case failed
}

struct AsyncOutlinedImageView: View {
    
    let filename: String
    
    @State private var image: UIImage?
    @State private var loadedFilename: String?
    
    init(filename: String) {
//        print("初始化图片视图：\(filename)")
        self.filename = filename
        
        // 1. 检查 Asset 图片
        if filename.hasPrefix("asset:") {
            let name = String(filename.dropFirst(6))
            _image = State(initialValue: UIImage(named: name))
            return
        }
        
        // 2、 检查内存缓存
        if let image = ImageManager.cachedImage(for: filename) {
            _image = State(initialValue: image)
            return
        }
        
        // 3. 检查图片命名
        guard filename.hasPrefix("custom:") else {
            return
        }
        
        // 4. 检查本地磁盘缓存
        let name = String(filename.dropFirst(7))
        
        if let cacheURL = try? ImageManager.cachedImagesDirectory()
            .appendingPathComponent(name),
           let image = UIImage(contentsOfFile: cacheURL.path) {
            // 保存到内存缓存
            ImageManager.cacheImage(image, for: filename)
            
            _image = State(initialValue: image)
            
            loadedFilename = filename
        } else {
            print("无法从 iCloud 中获取图片")
        }
    }
    
    var body: some View {
        
        Group {
            if let image {
                OutlinedImageView(
                    image: image
                )
            } else {
                ProgressView()
            }
        }
        .task(id: filename) {
//            print("执行图片任务：\(filename)")
//            print("当前已加载文件：\(loadedFilename ?? "nil")")
            
            // 当前图片已经对应目标文件
            if loadedFilename == filename {
                return
            }
            
            image = nil
            loadedFilename = nil
            
            do {
                print("更换当前图片：\(filename)")
                image = try await ImageManager.loadImage(
                    filename: filename
                )
                loadedFilename = filename
            } catch {
                print("图片加载失败：\(error)")
            }
        }
    }
}

