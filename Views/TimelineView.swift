// 导入 SwiftUI 框架，用于构建用户界面
import SwiftUI
// 导入 SwiftData 框架，用于数据持久化
import SwiftData

// 定义时间线视图，作为应用的主界面
struct TimelineView: View {
    // 从环境中获取 SwiftData 的模型上下文
    @Environment(\.modelContext) private var modelContext
    // 使用 @StateObject 创建并持有一个 ViewModel 实例
    @StateObject private var viewModel: TimelineViewModel

    // 状态变量：控制笔记编辑器的显示
    @State private var showingEditor = false
    // 状态变量：正在编辑的笔记（nil 表示新建）
    @State private var editingNote: Note?
    // 状态变量：被选中的笔记，用于显示详情
    @State private var selectedNote: Note?
    // 状态变量：控制详情页面的导航
    @State private var showingDetail = false
    // 状态变量：控制删除确认对话框的显示
    @State private var showingDeleteAlert = false
    // 状态变量：待删除的笔记
    @State private var noteToDelete: Note?

    // 初始化方法
    init() {
        // 使用 StateObject 包装 ViewModel，确保视图更新时 ViewModel 不会被重建
        _viewModel = StateObject(wrappedValue: TimelineViewModel())
    }

    // 定义视图的 body
    var body: some View {
        // 创建导航栈，管理视图层级
        NavigationStack {
            // 使用 Group 进行条件渲染
            Group {
                // 如果没有笔记，显示空状态提示
                if viewModel.filteredNotes.isEmpty {
                    // iOS 17+ 的空状态视图
                    ContentUnavailableView {
                        // 显示图标和标题
                        Label("没有笔记", systemImage: "note.text")
                    } description: {
                        // 显示提示文本
                        Text("点击右下角的 + 按钮创建第一篇笔记")
                    }
                } else {
                    // 有笔记时，显示可滚动列表
                    ScrollView {
                        // 使用 LazyVStack 懒加载，提高性能
                        LazyVStack(spacing: 16) {
                            // 遍历过滤后的笔记列表
                            ForEach(viewModel.filteredNotes) { note in
                                // 显示笔记卡片
                                NoteCardView(note: note)
                                    // 添加点击手势：进入详情页
                                    .onTapGesture {
                                        selectedNote = note
                                        showingDetail = true
                                    }
                                    // 添加长按手势：显示删除确认
                                    .onLongPressGesture {
                                        showingDeleteAlert = true
                                        noteToDelete = note
                                    }
                                    // 为每个笔记设置唯一 ID，用于动画
                                    .id(note.id)
                                    // 添加过渡动画
                                    .transition(.asymmetric(
                                        insertion: .scale.combined(with: .opacity),
                                        removal: .opacity
                                    ))
                                    // 当笔记出现时，检查是否需要加载更多
                                    .onAppear {
                                        if note.id == viewModel.notes.last?.id {
                                            viewModel.loadMoreNotesIfNeeded(currentNote: note)
                                        }
                                    }
                            }
                        }
                        // 添加内边距
                        .padding()
                    }
                }
            }
            // 设置导航栏标题
            .navigationTitle("时间线笔记")
            // 添加搜索栏，绑定到 ViewModel 的搜索文本
            .searchable(text: $viewModel.searchText, prompt: "搜索笔记...")
            // 在视图上叠加浮动操作按钮
            .overlay {
                VStack {
                    // 顶部留白
                    Spacer()

                    HStack {
                        // 左侧留白
                        Spacer()

                        // 创建浮动操作按钮（FAB）
                        Button(action: {
                            // 点击后显示笔记编辑器
                            showingEditor = true
                        }) {
                            // 加号图标
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundStyle(.white)
                                // 圆形按钮，56x56
                                .frame(width: 56, height: 56)
                                .background(Color.blue)
                                .clipShape(Circle())
                                // 添加阴影效果
                                .shadow(radius: 4)
                        }
                        .padding()
                    }
                }
            }
            // 模态弹出笔记编辑器
            .sheet(isPresented: $showingEditor) {
                // 传入正在编辑的笔记（nil 表示新建）
                NoteEditorView(note: editingNote)
            } onDismiss: {
                // 编辑器关闭时，清空编辑状态并重新加载笔记
                editingNote = nil
                viewModel.loadNotes()
            }
            // 导航到详情页面
            .navigationDestination(isPresented: $showingDetail) {
                // 如果有选中的笔记，显示详情页
                if let note = selectedNote {
                    NoteDetailView(note: note)
                }
            }
            // 删除确认对话框
            .alert("删除笔记", isPresented: $showingDeleteAlert) {
                // 取消按钮
                Button("取消", role: .cancel) { }
                // 删除按钮（destructive 样式，红色）
                Button("删除", role: .destructive) {
                    if let note = noteToDelete {
                        // 调用 ViewModel 的删除方法
                        viewModel.deleteNote(note)
                    }
                }
            } message: {
                // 对话框的提示消息
                Text("确定要删除这篇笔记吗？此操作无法撤销。")
            }
        }
        // 视图出现时，更新 ViewModel 的模型上下文
        .onAppear {
            viewModel.updateModelContext(modelContext)
        }
    }
}
