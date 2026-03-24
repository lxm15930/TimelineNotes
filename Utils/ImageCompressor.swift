import UIKit

struct ImageCompressor {
    static func compress(_ imageData: Data, maxSize: CGFloat = 1080, quality: CGFloat = 0.8) -> Data {
        guard let image = UIImage(data: imageData) else {
            return imageData
        }

        // 调整大小
        let scaledImage = scaleDown(image, to: maxSize)

        // 压缩
        return scaledImage.jpegData(compressionQuality: quality) ?? imageData
    }

    private static func scaleDown(_ image: UIImage, to maxSize: CGFloat) -> UIImage {
        let size = image.size

        // 如果图片已经足够小，直接返回
        if max(size.width, size.height) <= maxSize {
            return image
        }

        // 计算缩放比例
        let ratio = min(maxSize / size.width, maxSize / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)

        // 渲染缩放后的图片
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let scaledImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return scaledImage ?? image
    }
}
