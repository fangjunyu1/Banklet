//
//  InstanceMask.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/4.
//

import Vision
import UIKit
import CoreImage

struct InstanceMask {
    static func foregroundInstance(from: UIImage) throws -> UIImage {
        // 转换为 CgImage
        guard let cgImage = from.cgImage else {
            throw InstanceMaskError.cgImage
        }
        
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage)
        
        do {
            // 解析图片并获取结果
            try handler.perform([request])
            
            // 获取图片中的前景抠图
            guard let observation = request.results?.first else {
                throw InstanceMaskError.requestResults
            }
            
            // 获取图片中识别到的所有前景实例
            let instances = observation.allInstances
            
            // 提取识别到的所有的前景对象，并生成带有透明背景的高分辨率图片
            let imageBuffer = try observation.generateMaskedImage(
                ofInstances: instances,
                from: handler,
                croppedToInstancesExtent: false
            )
            
            let ciImage = CIImage(cvPixelBuffer: imageBuffer)
            
            let context = CIContext()
            
            guard let cgImage = context.createCGImage(
                ciImage,
                from: ciImage.extent
            ) else {
                throw InstanceMaskError.createCGImage
            }
            
            let resultImage = UIImage(cgImage: cgImage)
            
            // 返回 UIImage 图片
            return resultImage
        } catch {
            print(error)
            throw InstanceMaskError.other
        }
    }
}

enum InstanceMaskError: Error {
    case cgImage
    case requestResults
    case createCGImage
    case other
}
