// 导入 Foundation 框架，提供基础数据类型
import Foundation
// 导入 PDFKit 框架，用于 PDF 生成
import PDFKit
// 导入 UIKit 框架，用于图形绘制
import UIKit

// 笔记导出工具结构体
struct NoteExporter {
    // 将笔记导出为 PDF 文件
    // - Parameter note: 要导出的笔记对象
    // - Returns: PDF 文件的临时 URL，失败返回 nil
    static func exportToPDF(_ note: Note) -> URL? {
        // 设置 PDF 元数据
        let pdfMetaData = [
            kCGPDFContextCreator: "TimelineNotes",  // 创建者
            kCGPDFContextAuthor: "User",            // 作者
            kCGPDFContextTitle: note.attributedContent.string.prefix(50).description  // 标题（前 50 个字符）
        ]

        // 创建 PDF 渲染格式
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        // 创建 PDF 渲染器，A4 纸张尺寸（595 x 848 点）
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 848))

        // 生成 PDF 数据
        let data = renderer.pdfData { context in
            // 开始新页面
            context.beginPage()

            // 绘制标题（前 50 个字符）
            let title = note.attributedContent.string.prefix(50).description
            title.draw(in: CGRect(x: 50, y: 50, width: 495, height: 40), withAttributes: [
                .font: UIFont.boldSystemFont(ofSize: 24),  // 粗体，24 号
                .foregroundColor: UIColor.black  // 黑色
            ])

            // 绘制时间字符串
            let dateString = note.createdAt.formatted(date: .long, time: .standard)
            dateString.draw(in: CGRect(x: 50, y: 100, width: 495, height: 30), withAttributes: [
                .font: UIFont.systemFont(ofSize: 14),  // 14 号字体
                .foregroundColor: UIColor.gray  // 灰色
            ])

            // 绘制标签字符串
            let tagsString = note.tags.map { "#\($0)" }.joined(separator: " ")
            if !tagsString.isEmpty {
                tagsString.draw(in: CGRect(x: 50, y: 130, width: 495, height: 20), withAttributes: [
                    .font: UIFont.systemFont(ofSize: 12),  // 12 号字体
                    .foregroundColor: UIColor.blue  // 蓝色
                ])
            }

            // 绘制笔记内容
            let content = note.attributedContent.string
            let contentRect = CGRect(x: 50, y: 160, width: 495, height: 600)
            content.draw(in: contentRect, withAttributes: [
                .font: UIFont.systemFont(ofSize: 16),  // 16 号字体
                .foregroundColor: UIColor.black  // 黑色
            ])
        }

        // 保存到临时文件
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("note_\(note.id.uuidString).pdf")

        do {
            // 写入 PDF 数据到文件
            try data.write(to: tempURL)
            return tempURL
        } catch {
            // 写入失败，返回 nil
            return nil
        }
    }

    // 将笔记导出为纯文本文件
    // - Parameter note: 要导出的笔记对象
    // - Returns: 文本文件的临时 URL，失败返回 nil
    static func exportToText(_ note: Note) -> URL? {
        // 创建文本内容（Markdown 格式）
        let content = """
        # \(note.attributedContent.string.prefix(50).description)
        时间: \(note.createdAt.formatted(date: .long, time: .standard))
        标签: \(note.tags.map { "#\($0)" }.joined(separator: " "))

        \(note.attributedContent.string)
        """

        // 保存到临时文件
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("note_\(note.id.uuidString).txt")

        do {
            // 写入文本数据到文件（原子操作，UTF-8 编码）
            try content.write(to: tempURL, atomically: true, encoding: .utf8)
            return tempURL
        } catch {
            // 写入失败，返回 nil
            return nil
        }
    }
}
