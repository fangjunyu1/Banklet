//
//  AsyncImageView.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/20.
//


import SwiftUI
import UIKit

struct AsyncImageView: View {

    let filename: String

    @State private var image: UIImage?
    @State private var loadedFilename: String?

    init(filename: String) {

        print("初始化普通图片视图：\(filename)")

        self.filename = filename

        // 1. 检查 Asset 图片
        if filename.hasPrefix("asset:") {

            let name = String(filename.dropFirst(6))

            _image = State(initialValue: UIImage(named: name))
            _loadedFilename = State(initialValue: filename)

            return
        }

        // 2. 检查内存缓存
        if let image = ImageManager.cachedImage(for: filename) {

            _image = State(initialValue: image)
            _loadedFilename = State(initialValue: filename)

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
            _loadedFilename = State(initialValue: filename)

        } else {

            print("无法从本地缓存中获取图片")
        }
    }

    var body: some View {

        Group {

            if let image {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()

            } else {

                ProgressView()
            }
        }
        .task(id: filename) {

            print("执行普通图片任务：\(filename)")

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
