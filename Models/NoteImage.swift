import Foundation
import SwiftData

@Model
final class NoteImage {
    var id: UUID
    var imageData: Data
    var order: Int
    var note: Note?

    init(imageData: Data, order: Int) {
        self.id = UUID()
        self.imageData = imageData
        self.order = order
    }
}
