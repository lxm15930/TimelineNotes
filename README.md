# TimelineNotes

个人时间线笔记应用，用于记录生活瞬间。

## 功能

- ✨ 富文本笔记编辑（粗体、斜体、下划线）
- 📅 时间线浏览
- 🖼️ 图片支持（最多 9 张）
- 🏷️ 标签管理
- 🔍 搜索过滤
- 📤 PDF/文本导出
- 💾 纯本地存储（SwiftData）

## 技术栈

- **UI**: SwiftUI
- **数据**: SwiftData
- **系统**: iOS 17+
- **语言**: Swift 5.9+

## 项目设置

### 前置要求

- macOS 14.0+
- Xcode 15.0+
- iOS 17.0+ SDK

### 安装步骤

1. **克隆或下载项目**

```bash
git clone <repository-url>
cd demo1/TimelineNotes
```

2. **在 Xcode 中创建新项目**

   - 打开 Xcode
   - 选择 "File" > "New" > "Project"
   - 选择 "iOS" > "App"
   - 配置项目：
     - Product Name: `TimelineNotes`
     - Interface: `SwiftUI`
     - Storage: `SwiftData`
     - Language: `Swift`
     - Minimum Deploy Target: `iOS 17.0`

3. **导入源文件**

   将 `TimelineNotes/` 目录下的所有文件和文件夹导入到 Xcode 项目中：
   - Models/
   - Views/
   - ViewModels/
   - Utils/

4. **导入测试文件**

   将测试文件从 `Tests/TimelineNotesTests/` 导入到 Xcode 项目的测试目标中。

5. **配置 App 入口**

   在 `TimelineNotesApp.swift` 中添加以下代码：

   ```swift
   import SwiftUI
   import SwiftData

   @main
   struct TimelineNotesApp: App {
       var sharedModelContainer: ModelContainer = {
           let schema = Schema([Note.self, NoteImage.self])
           let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

           do {
               return try ModelContainer(for: schema, configurations: [modelConfiguration])
           } catch {
               fatalError("Could not create ModelContainer: \(error)")
           }
       }()

       var body: some Scene {
           WindowGroup {
               TimelineView()
           }
           .modelContainer(sharedModelContainer)
       }
   }
   ```

6. **运行项目**

   - 选择模拟器（如 iPhone 15 Pro）
   - 点击 Run 按钮 (Cmd + R)

## 测试

运行所有测试：

```bash
Cmd + U
```

测试覆盖：
- ✅ Note 模型创建和更新
- ✅ NoteImage 模型创建
- ✅ TimelineViewModel CRUD 操作
- ✅ 图片压缩功能

## 使用说明

### 创建笔记

1. 点击右下角的 `+` 按钮
2. 输入笔记内容
3. 添加标签（可选）
4. 添加图片（可选）
5. 点击"保存"

### 编辑笔记

- 点击笔记卡片进入编辑模式
- 修改内容后保存

### 删除笔记

- 长按笔记卡片
- 确认删除

### 搜索笔记

- 使用顶部搜索栏
- 支持搜索内容和标签

### 导出笔记

1. 点击笔记进入详情
2. 点击右上角菜单
3. 选择"导出 PDF"或"导出文本"

## 项目结构

```
TimelineNotes/
├── TimelineNotesApp.swift          # App 入口
├── Models/                         # 数据模型
│   ├── Note.swift                  # 笔记模型
│   └── NoteImage.swift             # 图片模型
├── Views/                          # 视图
│   ├── TimelineView.swift          # 主时间线
│   ├── NoteCardView.swift          # 笔记卡片
│   ├── NoteEditorView.swift        # 编辑器
│   ├── NoteDetailView.swift        # 详情页
│   └── Components/                 # 组件
│       ├── RichTextEditor.swift    # 富文本编辑器
│       ├── ImagePickerView.swift   # 图片选择器
│       └── ActivityViewController.swift  # 分享视图
├── ViewModels/                     # 视图模型
│   └── TimelineViewModel.swift     # 业务逻辑
└── Utils/                          # 工具类
    ├── ImageCompressor.swift       # 图片压缩
    └── NoteExporter.swift          # 导出功能
```

## 设计理念

### 极简白风格

- 简洁的界面设计
- 清晰的视觉层次
- 流畅的动画过渡

### 单层时间线

- 连续滚动浏览
- 相对时间显示
- 快速创建和编辑

### 纯本地存储

- 数据完全私密
- 无需网络连接
- 快速响应

## 后续扩展方向

- [ ] iCloud 同步
- [ ] iPad 主从式布局
- [ ] 主题自定义
- [ ] 数据统计
- [ ] Widget 支持

## 许可证

MIT License

## 作者

Created with ❤️ using Claude Code
