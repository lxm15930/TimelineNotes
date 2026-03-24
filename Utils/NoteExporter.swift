import Foundation
import PDFKit
import UIKit

struct NoteExporter {
    static func exportToPDF(_ note: Note) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "TimelineNotes",
            kCGPDFContextAuthor: "User",
            kCGPDFContextTitle: note.attributedContent.string.prefix(50).description
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 848)) // A4

        let data = renderer.pdfData { context in
            context.beginPage()

            // 标题
            let title = note.attributedContent.string.prefix(50).description
            title.draw(in: CGRect(x: 50, y: 50, width: 495, height: 40), withAttributes: [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ])

            // 时间
            let dateString = note.createdAt.formatted(date: .long, time: .standard)
            dateString.draw(in: CGRect(x: 50, y: 100, width: 495, height: 30), withAttributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.gray
            ])

            // 标签
            let tagsString = note.tags.map { "#\($0)" }.joined(separator: " ")
            if !tagsString.isEmpty {
                tagsString.draw(in: CGRect(x: 50, y: 130, width: 495, height: 20), withAttributes: [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.blue
                ])
            }

            // 内容
            let content = note.attributedContent.string
            let contentRect = CGRect(x: 50, y: 160, width: 495, height: 600)
            content.draw(in: contentRect, withAttributes: [
                .font: UIFont.systemFont(ofSize: 16),
                .foregroundColor: UIColor.black
            ])
        }

        // 保存到临时文件
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("note_\(note.id.uuidString).pdf")

        do {
            try data.write(to: tempURL)
            return tempURL
        } catch {
            return nil
        }
    }

    static func exportToText(_ note: Note) -> URL? {
        let content = """
        # \(note.attributedContent.string.prefix(50).description)
        时间: \(note.createdAt.formatted(date: .long, time: .standard))
        标签: \(note.tags.map { "#\($0)" }.joined(separator: " "))

        \(note.attributedContent.string)
        """

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("note_\(note.id.uuidString).txt")

        do {
            try content.write(to: tempURL, atomically: true, encoding: .utf8)
            return tempURL
        } catch {
            return nil
        }
    }
}
