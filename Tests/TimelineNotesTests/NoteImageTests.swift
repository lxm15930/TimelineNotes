import XCTest
@testable import TimelineNotes
import SwiftData

final class NoteImageTests: XCTestCase {
    func testNoteImageCreation() {
        let imageData = Data([0x00, 0x01, 0x02])
        let noteImage = NoteImage(imageData: imageData, order: 0)
        XCTAssertNotNil(noteImage.id)
        XCTAssertEqual(noteImage.imageData, imageData)
        XCTAssertEqual(noteImage.order, 0)
    }

    func testNoteImageOrder() {
        let imageData = Data([0x00, 0x01])
        let noteImage1 = NoteImage(imageData: imageData, order: 0)
        let noteImage2 = NoteImage(imageData: imageData, order: 1)

        XCTAssertEqual(noteImage1.order, 0)
        XCTAssertEqual(noteImage2.order, 1)
        XCTAssertLessThan(noteImage1.order, noteImage2.order)
    }

    func testNoteImageWithoutNote() {
        let imageData = Data([0x00])
        let noteImage = NoteImage(imageData: imageData, order: 0)
        XCTAssertNil(noteImage.note)
    }
}
