// 导入 SwiftUI 框架，用于构建用户界面
import SwiftUI
// 导入 SwiftData 框架，用于数据持久化
import SwiftData

// 使用 @MainActor 标记，确保所有操作在主线程执行
// final class 表示该类不能被继承
@MainActor
final class TimelineViewModel: ObservableObject {
    // 使用 @Published 包装，使 notes 成为可观察的属性
    // 当 notes 发生变化时，会自动通知视图更新
    @Published var notes: [Note] = []

    // 搜索文本，用于过滤笔记
    @Published var searchText: String = ""

    // SwiftData 的模型上下文，用于数据库操作
    private let modelContext: ModelContext

    // 分页加载的批量大小（每次加载 50 条）
    private var batchSize = 50

    // 初始化方法
    // - Parameter modelContext: 可选的模型上下文，如果未提供则创建内存中的测试上下文
    init(modelContext: ModelContext? = nil) {
        // 如果提供了 modelContext，直接使用
        if let modelContext = modelContext {
            self.modelContext = modelContext
        } else {
            // 如果未提供，创建一个内存中的临时上下文用于测试
            let schema = Schema([Note.self, NoteImage.self])
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            do {
                let container = try ModelContainer(for: schema, configurations: [configuration])
                self.modelContext = ModelContext(container)
            } catch {
                // 如果创建失败，抛出致命错误
                fatalError("Failed to create test ModelContext")
            }
        }

        // 初始化后立即加载笔记列表
        loadNotes()
    }

    // 从数据库加载所有笔记，按创建时间倒序排列
    func loadNotes() {
        // 创建获取描述符，按 createdAt 字段降序排序
        let descriptor = FetchDescriptor<Note>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        // 执行查询并更新 notes 属性
        notes = (try? modelContext.fetch(descriptor)) ?? []
    }

    // 创建新笔记
    // - Parameters:
    //   - content: 富文本内容
    //   - tags: 标签数组，默认为空
    func createNote(content: NSAttributedString, tags: [String] = []) {
        // 创建新的 Note 实例
        let note = Note(content: content, tags: tags)
        // 将笔记插入到数据库
        modelContext.insert(note)
        // 保存更改
        try? modelContext.save()
        // 重新加载笔记列表
        loadNotes()
    }

    // 更新现有笔记
    // - Parameters:
    //   - note: 要更新的笔记对象
    //   - content: 新的富文本内容
    //   - tags: 新的标签数组
    func updateNote(_ note: Note, content: NSAttributedString, tags: [String]) {
        // 更新笔记的内容
        note.attributedContent = content
        // 更新笔记的标签
        note.tags = tags
        // 保存更改
        try? modelContext.save()
        // 重新加载笔记列表
        loadNotes()
    }

    // 删除笔记
    // - Parameter note: 要删除的笔记对象
    func deleteNote(_ note: Note) {
        // 从数据库中删除笔记
        modelContext.delete(note)
        // 保存更改
        try? modelContext.save()
        // 重新加载笔记列表
        loadNotes()
    }

    // 计算属性：返回过滤后的笔记列表
    // 根据 searchText 对笔记进行过滤
    var filteredNotes: [Note] {
        // 如果搜索文本为空，返回所有笔记
        if searchText.isEmpty {
            return notes
        }

        // 过滤笔记：匹配内容或标签
        return notes.filter { note in
            // 检查笔记内容是否包含搜索文本（不区分大小写）
            let contentMatch = note.attributedContent.string.localizedCaseInsensitiveContains(searchText)
            // 检查标签中是否包含搜索文本（不区分大小写）
            let tagMatch = note.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            // 返回匹配内容或标签的笔记
            return contentMatch || tagMatch
        }
    }

    // 分页加载：当滚动到接近列表末尾时加载更多笔记
    // - Parameter currentNote: 当前显示的笔记
    func loadMoreNotesIfNeeded(currentNote: Note) {
        // 找到当前笔记在列表中的索引
        guard let lastIndex = notes.firstIndex(where: { $0.id == currentNote.id }),
              // 只有当接近列表末尾（最后 10 条）时才触发加载
              lastIndex >= notes.count - 10 else {
            return
        }

        // 创建获取描述符，获取所有笔记（不分页）
        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        // 如果数据库中有更多笔记
        if let allNotes = try? modelContext.fetch(descriptor),
           allNotes.count > notes.count {
            // 计算新的结束位置（当前数量 + 批量大小，或全部笔记数量）
            let endIndex = min(notes.count + batchSize, allNotes.count)
            // 更新笔记列表，包含更多笔记
            notes = Array(allNotes.prefix(endIndex))
        }
    }

    // 更新模型上下文（预留方法）
    // - Parameter modelContext: 新的模型上下文
    func updateModelContext(_ modelContext: ModelContext) {
        // 在实际使用中，这个方法可以用于更新 context
        // 当前实现为简化版本，不做任何操作
    }
}
