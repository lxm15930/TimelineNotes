import XCTest
@testable import TimelineNotes
import SwiftData

final class NoteTests: XCTestCase {
    func testNoteCreation() {
        let note = Note(content: NSAttributedString(string: "测试内容"), tags: ["测试"])
        XCTAssertNotNil(note.id)
        XCTAssertEqual(note.attributedContent.string, "测试内容")
        XCTAssertEqual(note.tags, ["测试"])
    }

    func testNoteTimestamps() {
        let note = Note(content: NSAttributedString(string: "测试"), tags: [])
        XCTAssertNotNil(note.createdAt)
        XCTAssertNotNil(note.updatedAt)
        XCTAssertTrue(note.updatedAt >= note.createdAt)
    }

    func testNoteAttributedContentUpdate() {
        let note = Note(content: NSAttributedString(string: "原始内容"), tags: [])
        note.attributedContent = NSAttributedString(string: "更新内容")
        XCTAssertEqual(note.attributedContent.string, "更新内容")
        XCTAssertTrue(note.updatedAt > note.createdAt)
    }

    func testEmptyTags() {
        let note = Note(content: NSAttributedString(string: "测试"), tags: [])
        XCTAssertTrue(note.tags.isEmpty)
        XCTAssertTrue(note.images.isEmpty)
    }
}
