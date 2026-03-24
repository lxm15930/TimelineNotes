// 导入 UIKit 框架，用于图像处理
import UIKit

// 图片压缩工具结构体
struct ImageCompressor {
    // 压缩图片数据
    // - Parameters:
    //   - imageData: 原始图片数据
    //   - maxSize: 最大尺寸（宽或高），默认 1080 像素
    //   - quality: JPEG 压缩质量（0.0-1.0），默认 0.8
    // - Returns: 压缩后的图片数据
    static func compress(_ imageData: Data, maxSize: CGFloat = 1080, quality: CGFloat = 0.8) -> Data {
        // 尝试将数据转换为 UIImage
        guard let image = UIImage(data: imageData) else {
            // 如果转换失败，返回原始数据
            return imageData
        }

        // 调整图片大小
        let scaledImage = scaleDown(image, to: maxSize)

        // 压缩为 JPEG 格式
        return scaledImage.jpegData(compressionQuality: quality) ?? imageData
    }

    // 私有方法：缩小图片到指定尺寸
    // - Parameters:
    //   - image: 原始图片
    //   - maxSize: 最大尺寸
    // - Returns: 缩小后的图片
    private static func scaleDown(_ image: UIImage, to maxSize: CGFloat) -> UIImage {
        // 获取原始图片尺寸
        let size = image.size

        // 如果图片已经足够小（宽高都小于等于最大尺寸），直接返回
        if max(size.width, size.height) <= maxSize {
            return image
        }

        // 计算缩放比例（保持宽高比）
        let ratio = min(maxSize / size.width, maxSize / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)

        // 创建图形上下文并绘制缩放后的图片
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let scaledImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        // 返回缩放后的图片（如果失败则返回原图）
        return scaledImage ?? image
    }
}
