import SwiftUI
import SwiftData

@MainActor
final class TimelineViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var searchText: String = ""

    private let modelContext: ModelContext
    private var batchSize = 50

    init(modelContext: ModelContext? = nil) {
        // 如果没有提供 context，创建一个临时的用于测试
        if let modelContext = modelContext {
            self.modelContext = modelContext
        } else {
            let schema = Schema([Note.self, NoteImage.self])
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            do {
                let container = try ModelContainer(for: schema, configurations: [configuration])
                self.modelContext = ModelContext(container)
            } catch {
                fatalError("Failed to create test ModelContext")
            }
        }

        loadNotes()
    }

    func loadNotes() {
        let descriptor = FetchDescriptor<Note>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        notes = (try? modelContext.fetch(descriptor)) ?? []
    }

    func createNote(content: NSAttributedString, tags: [String] = []) {
        let note = Note(content: content, tags: tags)
        modelContext.insert(note)
        try? modelContext.save()
        loadNotes()
    }

    func updateNote(_ note: Note, content: NSAttributedString, tags: [String]) {
        note.attributedContent = content
        note.tags = tags
        try? modelContext.save()
        loadNotes()
    }

    func deleteNote(_ note: Note) {
        modelContext.delete(note)
        try? modelContext.save()
        loadNotes()
    }

    var filteredNotes: [Note] {
        if searchText.isEmpty {
            return notes
        }

        return notes.filter { note in
            let contentMatch = note.attributedContent.string.localizedCaseInsensitiveContains(searchText)
            let tagMatch = note.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            return contentMatch || tagMatch
        }
    }

    func loadMoreNotesIfNeeded(currentNote: Note) {
        guard let lastIndex = notes.firstIndex(where: { $0.id == currentNote.id }),
              lastIndex >= notes.count - 10 else {
            return
        }

        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        if let allNotes = try? modelContext.fetch(descriptor),
           allNotes.count > notes.count {
            let endIndex = min(notes.count + batchSize, allNotes.count)
            notes = Array(allNotes.prefix(endIndex))
        }
    }

    func updateModelContext(_ modelContext: ModelContext) {
        // 在实际使用中，这个方法可以用于更新 context
        // 当前实现为简化版本
    }
}
