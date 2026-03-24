import XCTest
@testable import TimelineNotes
import SwiftData

@MainActor
final class TimelineViewModelTests: XCTestCase {
    func testCreateNote() {
        let viewModel = TimelineViewModel()
        let initialCount = viewModel.notes.count

        viewModel.createNote(content: NSAttributedString(string: "新笔记"), tags: [])

        XCTAssertEqual(viewModel.notes.count, initialCount + 1)
        XCTAssertEqual(viewModel.notes.first?.attributedContent.string, "新笔记")
    }

    func testDeleteNote() {
        let viewModel = TimelineViewModel()
        viewModel.createNote(content: NSAttributedString(string: "要删除的笔记"), tags: [])

        if let note = viewModel.notes.first {
            viewModel.deleteNote(note)
            XCTAssertTrue(viewModel.notes.isEmpty)
        }
    }

    func testSearchNotes() {
        let viewModel = TimelineViewModel()
        viewModel.createNote(content: NSAttributedString(string: "Swift 编程"), tags: ["技术"])
        viewModel.createNote(content: NSAttributedString(string: "生活记录"), tags: ["生活"])

        viewModel.searchText = "Swift"
        XCTAssertTrue(viewModel.filteredNotes.allSatisfy { $0.attributedContent.string.contains("Swift") })

        viewModel.searchText = "技术"
        XCTAssertTrue(viewModel.filteredNotes.allSatisfy { $0.tags.contains("技术") })
    }

    func testSearchEmpty() {
        let viewModel = TimelineViewModel()
        viewModel.createNote(content: NSAttributedString(string: "测试"), tags: [])

        viewModel.searchText = ""
        XCTAssertEqual(viewModel.filteredNotes.count, viewModel.notes.count)
    }
}
