//
//  OutlinedImage.swift
//  piglet
//
//  Created by 方君宇 on 2026/10/31.
//

import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

struct OutlinedImageView: View {
    @Environment(\.self) private var environment
    
    let name: String?
    let color: Color
    let radius: CGFloat
    let image: UIImage?
    
    // 复用 Core Image 上下文
    private static let context = CIContext()
    
    // 图片处理缓存
    private static let imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 100
        cache.totalCostLimit = 100 * 1024 * 1024
        return cache
    }()
    
    init(
        name: String,
        color: Color = AppColor.defaultBackground,
        radius: CGFloat = 10
    ) {
        self.name = name
        self.color = color
        self.radius = radius
        self.image = nil
    }
    
    init(
        image: UIImage,
        color: Color = AppColor.defaultBackground,
        radius: CGFloat = 10
    ) {
        self.name = nil
        self.color = color
        self.radius = radius
        self.image = image
    }
    
    private var sourceImage: UIImage? {
        // 优先使用传入的 UIImage
        if let image {
            return image
        }
        
        // 否则根据名称加载图片
        guard let name else {
            return nil
        }
        
        guard let image = UIImage(named: name) else {
            print("图片加载失败：\(name)")
            return nil
        }
        
        return image
    }
    
    // MARK: - Cache Key
    
    private func makeCacheKey(
        cgImage: CGImage,
        displayWidth: CGFloat,
        radiusInPixels: CGFloat,
        resolvedColor: Color.Resolved
    ) -> NSString {
        
        let imageIdentifier = name ?? String(
            describing: ObjectIdentifier(cgImage)
        )
        
        let key = [
            imageIdentifier,
            "\(cgImage.width)x\(cgImage.height)",
            "\(cgImage.bytesPerRow)",
            "\(displayWidth)",
            "\(radiusInPixels)",
            "\(resolvedColor.red)",
            "\(resolvedColor.green)",
            "\(resolvedColor.blue)",
            "\(resolvedColor.opacity)"
        ].joined(separator: "_")
        
        return NSString(string: key)
    }
    
    private func outlinedImage(displayWidth: CGFloat) -> UIImage? {
        
        guard let image = sourceImage else {
            return nil
        }
        
        let normalizedImage = image.normalizedOrientation()
        
        guard let cgImage = normalizedImage.cgImage else {
            return nil
        }
        
        let ciImage = CIImage(cgImage: cgImage)
        
        let imageScale = normalizedImage.scale
        
        let sourceWidth = CGFloat(cgImage.width) / imageScale
        
        guard displayWidth > 0 else {
            return nil
        }
        
        // 计算原始图片的显示缩放比例
        let displayScale = displayWidth / sourceWidth
        
        // 将 SwiftUI 描边宽度转换为 Core Image 像素半径
        let radiusInPixels = radius * imageScale / displayScale
        
        // 解析动态颜色
        let resolvedColor = color.resolve(in: environment)
        
        // 生成缓存 Key
        let cacheKey = makeCacheKey(
            cgImage: cgImage,
            displayWidth: displayWidth,
            radiusInPixels: radiusInPixels,
            resolvedColor: resolvedColor
        )
        
        // 优先读取缓存
        if let cachedImage = Self.imageCache.object(forKey: cacheKey) {
            return cachedImage
        }
        
        // 扩大画布
        let padding = ceil(radiusInPixels) + 2
        
        let outputExtent = ciImage.extent.insetBy(
            dx: -padding,
            dy: -padding
        )
        
        // 提取 Alpha 通道
        let alphaFilter = CIFilter.colorMatrix()
        alphaFilter.inputImage = ciImage
        
        let alphaVector = CIVector(
            x: 0, y: 0, z: 0, w: 1
        )
        
        alphaFilter.rVector = alphaVector
        alphaFilter.gVector = alphaVector
        alphaFilter.bVector = alphaVector
        alphaFilter.aVector = alphaVector
        
        alphaFilter.biasVector = CIVector(
            x: 0, y: 0, z: 0, w: 0
        )
        
        guard let alphaImage = alphaFilter.outputImage?
            .cropped(to: outputExtent) else {
            return nil
        }
        
        // 扩展 Alpha 轮廓
        let morphology = CIFilter.morphologyMaximum()
        morphology.inputImage = alphaImage
        morphology.radius = Float(radiusInPixels)
        
        guard let expandedImage = morphology.outputImage else {
            return nil
        }
        
        // 创建描边颜色
        let ciColor = CIColor(
            red: CGFloat(resolvedColor.red),
            green: CGFloat(resolvedColor.green),
            blue: CGFloat(resolvedColor.blue),
            alpha: CGFloat(resolvedColor.opacity)
        )
        
        let colorImage = CIImage(
            color: ciColor
        ).cropped(to: outputExtent)
        
        // 使用 Alpha 蒙版填充颜色
        let mask = CIFilter.blendWithMask()
        
        mask.inputImage = colorImage
        
        mask.backgroundImage = CIImage(
            color: .clear
        ).cropped(to: outputExtent)
        
        mask.maskImage = expandedImage
        
        guard let outlineImage = mask.outputImage else {
            return nil
        }
        
        // 覆盖原始图片
        let composite = CIFilter.sourceOverCompositing()
        composite.inputImage = ciImage
        composite.backgroundImage = outlineImage
        
        guard let output = composite.outputImage,
              let result = Self.context.createCGImage(
                output,
                from: outputExtent
              ) else {
            return nil
        }
        
        let outputImage = UIImage(
            cgImage: result,
            scale: imageScale,
            orientation: .up
        )
        
        // 保存缓存
        let cost = result.bytesPerRow * result.height
        
        Self.imageCache.setObject(
            outputImage,
            forKey: cacheKey,
            cost: cost
        )
        
        return outputImage
    }
    
    var body: some View {
        GeometryReader { geometry in
            if let result = outlinedImage(
                displayWidth: geometry.size.width
            ) {
                Image(uiImage: result)
                    .resizable()
                    .scaledToFit()
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: .center
                    )
            }
        }
        .aspectRatio(
            sourceImage?.size ?? CGSize(width: 1, height: 1),
            contentMode: .fit
        )
    }
}

#Preview {
    RootView()
        .modelContainer(PiggyBank.preview)
        .environment(SoundManager.shared) // 加载音乐环境
        .environment(AppStorageManager.shared)    // 加载 UserDefaults 属性环境
        .environment(IAPManager.shared)    // 加载内购商品环境
        .environment(ModelConfigManager.shared)    // 加载 iCloud 配置环境
        .modelContainer(ModelContainerManager.shared.container)   // 加载 iCloud 容器环境
}
