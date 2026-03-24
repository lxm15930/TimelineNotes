import SwiftUI
import SwiftData

struct TimelineView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: TimelineViewModel
    @State private var showingEditor = false
    @State private var editingNote: Note?
    @State private var selectedNote: Note?
    @State private var showingDetail = false
    @State private var showingDeleteAlert = false
    @State private var noteToDelete: Note?

    init() {
        _viewModel = StateObject(wrappedValue: TimelineViewModel())
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.filteredNotes.isEmpty {
                    ContentUnavailableView {
                        Label("没有笔记", systemImage: "note.text")
                    } description: {
                        Text("点击右下角的 + 按钮创建第一篇笔记")
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.filteredNotes) { note in
                                NoteCardView(note: note)
                                    .onTapGesture {
                                        selectedNote = note
                                        showingDetail = true
                                    }
                                    .onLongPressGesture {
                                        showingDeleteAlert = true
                                        noteToDelete = note
                                    }
                                    .id(note.id)
                                    .transition(.asymmetric(
                                        insertion: .scale.combined(with: .opacity),
                                        removal: .opacity
                                    ))
                                    .onAppear {
                                        if note.id == viewModel.notes.last?.id {
                                            viewModel.loadMoreNotesIfNeeded(currentNote: note)
                                        }
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("时间线笔记")
            .searchable(text: $viewModel.searchText, prompt: "搜索笔记...")
            .overlay {
                VStack {
                    Spacer()

                    HStack {
                        Spacer()

                        Button(action: {
                            showingEditor = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding()
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(note: editingNote)
            } onDismiss: {
                editingNote = nil
                viewModel.loadNotes()
            }
            .navigationDestination(isPresented: $showingDetail) {
                if let note = selectedNote {
                    NoteDetailView(note: note)
                }
            }
            .alert("删除笔记", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    if let note = noteToDelete {
                        viewModel.deleteNote(note)
                    }
                }
            } message: {
                Text("确定要删除这篇笔记吗？此操作无法撤销。")
            }
        }
        .onAppear {
            viewModel.updateModelContext(modelContext)
        }
    }
}
