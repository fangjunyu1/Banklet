//
//  UIImage.swift
//  piglet
//
//  Created by 方君宇 on 2026/12/5.
//

import UIKit

extension UIImage {

    // 修正图片方向，将方向信息转换为实际像素方向
    func normalizedOrientation() -> UIImage {

        guard imageOrientation != .up else {
            return self
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(
            size: size,
            format: format
        )

        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
