# TimelineNotes - Xcode 项目设置指南

## 在 Xcode 中创建项目

由于 iOS 开发需要 macOS 和 Xcode，请按照以下步骤在 Xcode 中创建项目：

### 1. 创建新项目

1. 打开 Xcode
2. 选择 "File" > "New" > "Project"
3. 选择 "iOS" > "App"
4. 点击 "Next"

### 2. 配置项目

- **Product Name**: `TimelineNotes`
- **Team**: 选择您的开发团队
- **Organization Identifier**: `com.yourname`
- **Bundle Identifier**: 自动生成
- **Interface**: `SwiftUI`
- **Storage**: `SwiftData`
- **Language**: `Swift`
- **Minimum Deploy Target**: `iOS 17.0`

### 3. 保存项目

选择一个位置保存项目（建议与这个目录相同的位置）

### 4. 导入源文件

将以下文件和文件夹从 `TimelineNotes/` 目录复制到 Xcode 项目中：

```
TimelineNotes/
├── Models/
│   ├── Note.swift
│   └── NoteImage.swift
├── Views/
│   ├── Components/
│   │   ├── RichTextEditor.swift
│   │   ├── ImagePickerView.swift
│   │   └── ActivityViewController.swift
│   ├── TimelineView.swift
│   ├── NoteCardView.swift
│   ├── NoteEditorView.swift
│   └── NoteDetailView.swift
├── ViewModels/
│   └── TimelineViewModel.swift
└── Utils/
    ├── ImageCompressor.swift
    └── NoteExporter.swift
```

### 5. 导入测试文件

将测试文件复制到 Xcode 项目的测试目标中：

```
TimelineNotesTests/
├── NoteTests.swift
├── NoteImageTests.swift
├── TimelineViewModelTests.swift
└── ImageCompressorTests.swift
```

### 6. 配置项目

1. 选择项目文件（蓝色图标）
2. 选择 "TimelineNotes" 目标
3. 在 "Signing & Capabilities" 中配置签名
4. 在 "Build Settings" 中确认 iOS Deployment Target 为 17.0

### 7. 运行项目

1. 选择模拟器（如 iPhone 15 Pro）
2. 点击 Run 按钮 (Cmd + R)

## 项目结构说明

```
TimelineNotes/
├── TimelineNotesApp.swift          # App 入口（由 Xcode 生成，需手动修改）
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

## 依赖项

项目使用以下框架（iOS 内置，无需额外安装）：
- SwiftUI
- SwiftData
- PhotosUI
- PDFKit

## 测试

运行测试：Cmd + U

所有测试文件已包含在项目中。
