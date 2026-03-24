import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var content: Data
    var createdAt: Date
    var updatedAt: Date
    var images: [NoteImage]
    var tags: [String]

    init(content: NSAttributedString, tags: [String] = []) {
        self.id = UUID()
        self.createdAt = Date()
        self.updatedAt = Date()
        self.tags = tags
        self.images = []

        // 将 NSAttributedString 转换为 Data 存储
        self.content = (try? NSKeyedArchiver.archivedData(withRootObject: content, requiringSecureCoding: false)) ?? Data()
    }

    var attributedContent: NSAttributedString {
        get {
            guard let attr = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: content) else {
                return NSAttributedString(string: "")
            }
            return attr
        }
        set {
            content = (try? NSKeyedArchiver.archivedData(withRootObject: newValue, requiringSecureCoding: false)) ?? Data()
            updatedAt = Date()
        }
    }
}
