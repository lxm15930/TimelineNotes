// 导入 Foundation 框架，提供基础数据类型
import Foundation
// 导入 SwiftData 框架，用于数据持久化
import SwiftData

// 使用 @Model 宏符标记 Note 类，使其成为 SwiftData 管理的数据模型
@Model
final class Note {
    // 笔记的唯一标识符
    var id: UUID
    // 存储富文本内容的数据（归档后的 NSAttributedString）
    var content: Data
    // 笔记创建时间
    var createdAt: Date
    // 笔记最后更新时间
    var updatedAt: Date
    // 笔记关联的图片列表（一对多关系）
    var images: [NoteImage]
    // 笔记的标签列表
    var tags: [String]

    // 初始化方法，创建新笔记
    // - Parameters:
    //   - content: 富文本内容
    //   - tags: 标签数组，默认为空
    init(content: NSAttributedString, tags: [String] = []) {
        // 生成新的唯一标识符
        self.id = UUID()
        // 设置创建时间为当前时间
        self.createdAt = Date()
        // 设置更新时间为当前时间
        self.updatedAt = Date()
        // 保存标签
        self.tags = tags
        // 初始化图片列表为空
        self.images = []

        // 将 NSAttributedString 归档为 Data 以便存储
        // 使用 NSKeyedArchiver 将富文本转换为二进制数据
        self.content = (try? NSKeyedArchiver.archivedData(withRootObject: content, requiringSecureCoding: false)) ?? Data()
    }

    // 计算属性：提供对 NSAttributedString 的访问
    // 将存储的 Data 自动转换为 NSAttributedString
    var attributedContent: NSAttributedString {
        // getter: 从 Data 中解档并返回 NSAttributedString
        get {
            // 尝试从 Data 中解档 NSAttributedString
            guard let attr = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: content) else {
                // 如果解档失败，返回空字符串
                return NSAttributedString(string: "")
            }
            return attr
        }
        // setter: 将 NSAttributedString 归档为 Data 并存储
        set {
            // 将新的 NSAttributedString 归档为 Data
            content = (try? NSKeyedArchiver.archivedData(withRootObject: newValue, requiringSecureCoding: false)) ?? Data()
            // 更新最后修改时间
            updatedAt = Date()
        }
    }
}
