// 导入 SwiftUI 框架，用于构建用户界面
import SwiftUI

// 定义笔记卡片视图，用于在时间线中显示单篇笔记的预览
struct NoteCardView: View {
    // 要显示的笔记对象
    let note: Note
    // 状态变量：跟踪卡片是否被按下
    @State private var isPressed = false

    // 定义视图的 body
    var body: some View {
        // 垂直堆叠布局，左对齐，间距 12
        VStack(alignment: .leading, spacing: 12) {
            // 显示相对时间（如"2小时前"）
            Text(note.createdAt, style: .relative)
                .font(.caption)  // 使用小号字体
                .foregroundStyle(.secondary)  // 使用次要颜色（灰色）

            // 显示笔记内容预览
            Text(note.attributedContent.string)
                .font(.body)  // 使用正文字体
                .lineLimit(3)  // 最多显示 3 行
                .foregroundStyle(.primary)  // 使用主要颜色（黑色）

            // 如果笔记有图片，显示图片预览
            if !note.images.isEmpty {
                // 水平滚动视图，隐藏滚动指示器
                ScrollView(.horizontal, showsIndicators: false) {
                    // 水平堆叠布局，间距 8
                    HStack(spacing: 8) {
                        // 遍历图片，按 order 字段排序
                        ForEach(note.images.sorted(by: { $0.order < $1.order })) { noteImage in
                            // 将图片数据转换为 UIImage
                            if let uiImage = UIImage(data: noteImage.imageData) {
                                // 显示图片
                                Image(uiImage: uiImage)
                                    .resizable()  // 允许调整大小
                                    .scaledToFill()  // 填充整个空间，保持宽高比
                                    .frame(width: 80, height: 80)  // 设置缩略图大小
                                    .clipShape(RoundedRectangle(cornerRadius: 8))  // 圆角矩形裁剪
                            }
                        }
                    }
                }
            }

            // 如果笔记有标签，显示标签列表
            if !note.tags.isEmpty {
                // 水平滚动视图，隐藏滚动指示器
                ScrollView(.horizontal, showsIndicators: false) {
                    // 水平堆叠布局，间距 8
                    HStack(spacing: 8) {
                        // 遍历标签
                        ForEach(note.tags, id: \.self) { tag in
                            // 显示标签文本
                            Text("#\(tag)")
                                .font(.caption)  // 使用小号字体
                                .padding(.horizontal, 8)  // 水平内边距
                                .padding(.vertical, 4)  // 垂直内边距
                                .background(Color(.systemGray5))  // 浅灰背景
                                .clipShape(Capsule())  // 胶囊形状
                        }
                    }
                }
            }
        }
        .padding()  // 添加内边距
        .frame(maxWidth: .infinity, alignment: .leading)  // 占满可用宽度，左对齐
        .background(Color(.systemGray6))  // 浅灰背景
        .clipShape(RoundedRectangle(cornerRadius: 12))  // 圆角矩形裁剪
        // 根据按压状态缩放卡片（0.98 倍 = 略微缩小）
        .scaleEffect(isPressed ? 0.98 : 1.0)
        // 平滑动画，时长 0.1 秒
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onTapGesture {
            // 点击时：设置按压状态为 true
            withAnimation {
                isPressed = true
            }
            // 0.1 秒后恢复
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
            }
        }
    }
}

// SwiftUI 预览
#Preview {
    NavigationStack {
        TimelineView()
    }
}
