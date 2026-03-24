// 导入 Foundation 框架，提供基础数据类型
import Foundation
// 导入 SwiftData 框架，用于数据持久化
import SwiftData

// 使用 @Model 宏符标记 NoteImage 类，使其成为 SwiftData 管理的数据模型
@Model
final class NoteImage {
    // 图片的唯一标识符
    var id: UUID
    // 图片的二进制数据（压缩后的 JPEG 或 PNG）
    var imageData: Data
    // 图片的显示顺序（用于多图排序）
    var order: Int
    // 反向关系：指向所属的笔记（可选）
    var note: Note?

    // 初始化方法，创建新的图片记录
    // - Parameters:
    //   - imageData: 图片的二进制数据
    //   - order: 图片的显示顺序
    init(imageData: Data, order: Int) {
        // 生成新的唯一标识符
        self.id = UUID()
        // 保存图片数据
        self.imageData = imageData
        // 保存显示顺序
        self.order = order
    }
}
