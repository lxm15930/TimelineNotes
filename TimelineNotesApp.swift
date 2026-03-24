// 导入 SwiftUI 框架，用于构建用户界面
import SwiftUI
// 导入 SwiftData 框架，用于数据持久化
import SwiftData

// 定义应用的主入口结构体，遵循 App 协议
@main
struct TimelineNotesApp: App {
    // 定义共享的 SwiftData 模型容器，使用闭包初始化
    var sharedModelContainer: ModelContainer = {
        // 创建 SwiftData 数据模型定义，包含 Note 和 NoteImage 两个实体
        let schema = Schema([Note.self, NoteImage.self])
        // 创建模型配置，指定 schema 并设置为持久化存储（非内存存储）
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        // 尝试创建并返回 ModelContainer
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            // 如果创建失败，抛出致命错误并显示错误信息
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    // 定义应用的场景（Scene）内容
    var body: some Scene {
        // 创建窗口组场景，这是 iOS 应用的主场景
        WindowGroup {
            // 显示时间线视图作为应用的主界面
            TimelineView()
        }
        // 将 SwiftData 容器注入到视图层次中，使所有子视图都可以访问数据
        .modelContainer(sharedModelContainer)
    }
}
