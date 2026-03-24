import XCTest
@testable import TimelineNotes
import UIKit

final class ImageCompressorTests: XCTestCase {
    func testCompressImage() {
        // 创建测试图片
        let size = CGSize(width: 2000, height: 2000)
        UIGraphicsBeginImageContext(size)
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(UIColor.red.cgColor)
        context?.fill(CGRect(origin: .zero, size: size))
        let testImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        guard let imageData = testImage?.jpegData(compressionQuality: 1.0) else {
            XCTFail("Failed to create test image")
            return
        }

        // 压缩
        let compressed = ImageCompressor.compress(imageData)

        // 验证压缩后大小
        XCTAssertLessThan(compressed.count, imageData.count)
        XCTAssertNotNil(UIImage(data: compressed))
    }

    func testSmallImageNotCompressed() {
        // 创建小图片（不需要压缩）
        let size = CGSize(width: 500, height: 500)
        UIGraphicsBeginImageContext(size)
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(UIColor.blue.cgColor)
        context?.fill(CGRect(origin: .zero, size: size))
        let testImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        guard let imageData = testImage?.jpegData(compressionQuality: 1.0) else {
            XCTFail("Failed to create test image")
            return
        }

        // 压缩
        let compressed = ImageCompressor.compress(imageData)

        // 小图片不应该被缩放（但可能被压缩质量）
        XCTAssertNotNil(UIImage(data: compressed))
    }

    func testInvalidImageData() {
        let invalidData = Data([0x00, 0x01, 0x02])
        let result = ImageCompressor.compress(invalidData)

        // 无效数据应该原样返回
        XCTAssertEqual(result, invalidData)
    }
}
