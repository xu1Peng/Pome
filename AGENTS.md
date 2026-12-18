# Pome

## 项目概览

Pome 是一个使用 Swift、UIKit 和 SwiftUI 构建的 iOS 诗词应用。应用提供古典诗词阅读、学习模块、推荐、搜索、诗词详情、朗读和收藏功能。

## 架构约定

- 保持现有混合结构：UIKit 负责应用外壳、TabBar、导航控制器和部分旧页面；SwiftUI 负责主要内容页面和可复用诗词 UI。
- 功能页面放在 `Pome/Features/<FeatureName>/` 下。
- 共享领域模型、服务、状态存储、主题值和可复用视图放在 `Pome/Shared/` 下。
- 从 UIKit 导航流打开 SwiftUI 页面时，使用 `UIHostingController`。
- 全局状态优先使用现有单例服务：`PoemService.shared` 管理诗词数据，`FavoritePoemStore.shared` 管理收藏。

## 诗词数据

- `Poem` 是诗词的标准模型。加载、合并或创建诗词时，不要破坏它的稳定 ID 逻辑。
- `PoemService` 是已加载诗词的事实来源。它会合并内置资源、本地缓存和今日诗词 API 数据。
- 内置诗词集通过 `PoemResourceLoader` 加载；新增内置 JSON 诗词集时，应接入这里，不要在视图里临时解码。
- 不要让 UI 渲染依赖网络数据。离线时应用仍应能使用内置或本地诗词。
- 新增推荐、搜索或学习相关行为时，优先使用可复现的本地排序逻辑，而不是只依赖远程接口。

## UI 约定

- SwiftUI 页面中的颜色、间距、圆角和阴影优先使用 `AppTheme`。
- 界面应保持安静、适合阅读：浅色背景、卡片承载内容、诗文使用衬线字体、系统图标克制使用。
- 面向用户的文案使用中文，除非所在页面已有明确的其他语言约定。
- 诗词卡片和列表行应可点击；按现有模式使用 `Button` 或 `NavigationLink`，必要时搭配 `PlainButtonStyle`。
- 如果 `AppTheme` 已有合适值，不要在功能代码里内联新增颜色、间距或卡片样式。

## 导航约定

- 诗词详情统一打开 `PoemDetailView(poem:)`。
- 从 UIKit 控制器 push SwiftUI 页面时，使用 `UIHostingController`；详情类流程应设置 `hidesBottomBarWhenPushed = true`。
- 在嵌入 UIKit 导航栈的 SwiftUI 页面里，沿用现有 `NavigationControllerReader`/resolver 模式，不要引入另一套导航系统。

## 测试与验证

- Xcode scheme 是 `Pome`；targets 包括 `Pome`、`PomeTests` 和 `PomeUITests`。
- 对纯排序、加载、模型和状态存储行为，优先补充聚焦的单元测试。
- UI 变更应在 Xcode 或可用的 `xcodebuild` 环境中验证。当前环境可能受 CoreSimulator 和 DerivedData 权限限制；如果因此无法完整构建或运行 UI 测试，需要明确说明。
- 除非新增源码或资源文件必须加入 Xcode 工程，否则不要手动修改 `Pome.xcodeproj/project.pbxproj`。

## 仓库维护

- 修改范围应紧贴当前请求的功能或修复。
- 除非任务明确要求处理诗词数据，否则不要重写内置诗词 JSON。
- 不要移除用户已有工作或未跟踪的 setup 文件，例如 `.agents/` 和 `skills-lock.json`。
- 当页面开始承载较多行为时，优先拆出小而有名的 Swift 类型，避免把所有逻辑堆在大型 view body 中。

## Agent skills

### Issue tracker

本仓库的 Issues 和 PRD 通过 `xu1Peng/Pome` 的 GitHub Issues 跟踪。见 `docs/agents/issue-tracker.md`。

### Triage labels

本仓库使用默认的五个 triage 标签。见 `docs/agents/triage-labels.md`。

### Domain docs

本仓库使用 single-context 领域文档布局。见 `docs/agents/domain.md`。
