import SwiftUI
import SwiftData
import PhotosUI

struct NoteEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var content: NSAttributedString
    @State private var tags: [String]
    @State private var newTag: String = ""
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedImages: [Data] = []
    let noteToEdit: Note?

    init(note: Note? = nil) {
        self.noteToEdit = note
        _content = State(initialValue: note?.attributedContent ?? NSAttributedString(string: ""))
        _tags = State(initialValue: note?.tags ?? [])
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 富文本编辑器
                    RichTextEditor(attributedText: $content)
                        .frame(minHeight: 200)

                    Divider()

                    // 标签区域
                    VStack(alignment: .leading, spacing: 12) {
                        Text("标签")
                            .font(.headline)

                        // 已有标签
                        FlowLayout(spacing: 8) {
                            ForEach(tags, id: \.self) { tag in
                                TagChip(tag: tag) {
                                    tags.removeAll { $0 == tag }
                                }
                            }
                        }

                        // 添加标签
                        HStack {
                            TextField("添加标签", text: $newTag)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit {
                                    addTag()
                                }

                            Button("添加") {
                                addTag()
                            }
                            .disabled(newTag.isEmpty || newTag.hasPrefix("#"))
                        }
                    }
                    .padding()

                    Divider()

                    // 图片选择器
                    ImagePickerView(
                        selectedItems: $selectedItems,
                        selectedImages: $selectedImages
                    )

                    // 已选图片预览
                    if !selectedImages.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, imageData in
                                    if let uiImage = UIImage(data: imageData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 100, height: 100)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle(noteToEdit == nil ? "新建笔记" : "编辑笔记")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveNote()
                    }
                }
            }
        }
    }

    private func addTag() {
        let tag = newTag.trimmingCharacters(in: .whitespaces)
        if !tag.isEmpty && !tags.contains(tag) {
            tags.append(tag)
        }
        newTag = ""
    }

    private func saveNote() {
        if let note = noteToEdit {
            // 更新现有笔记
            note.attributedContent = content
            note.tags = tags

            // 删除旧图片
            for oldImage in note.images {
                modelContext.delete(oldImage)
            }

            // 添加新图片
            for (index, imageData) in selectedImages.enumerated() {
                let compressedData = ImageCompressor.compress(imageData)
                let noteImage = NoteImage(imageData: compressedData, order: index)
                modelContext.insert(noteImage)
            }
        } else {
            // 创建新笔记
            let newNote = Note(content: content, tags: tags)
            modelContext.insert(newNote)

            // 添加图片
            for (index, imageData) in selectedImages.enumerated() {
                let compressedData = ImageCompressor.compress(imageData)
                let noteImage = NoteImage(imageData: compressedData, order: index)
                noteImage.note = newNote
                modelContext.insert(noteImage)
            }
        }

        try? modelContext.save()
        dismiss()
    }
}

struct TagChip: View {
    let tag: String
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text("#\(tag)")
                .font(.caption)

            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.systemGray5))
        .clipShape(Capsule())
    }
}

// FlowLayout 用于标签换行
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                     y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    struct FlowResult {
        var positions: [CGPoint] = []
        var size: CGSize = .zero

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }

            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}
