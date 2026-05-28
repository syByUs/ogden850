# 实现计划：Ogden Survival Rebuild

## 概述

按模块顺序实现四大重构目标：底层数据扩展 → UI/UX 重塑 → 功能页面微调 → AI 外挂预留。每个模块内部先实现核心逻辑，再接入 UI，最后通过检查点验证。

---

## 任务列表

- [-] 1. 模块一：底层数据结构重构

  - [x] 1.1 扩展 Word 数据模型，新增 WordCombination 类
    - 在 `lib/domain/word.dart` 中新增 `WordCombination` 类，包含 `phrase`、`meaning`、`exampleEn`、`exampleCn` 四个字段，实现 `fromJson`/`toJson`/`==`/`hashCode`
    - 在 `Word` 类中新增 `isGolden18`（bool，默认 false）、`combinations`（List<WordCombination>，默认 []）、`advancedReplacements`（List<String>，默认 []）、`survivalPhrases`（List<String>，默认 []）四个字段
    - 更新 `Word.fromJson`：新字段缺失时使用默认值，不抛出异常（向后兼容）
    - 更新 `Word.toJson`、`Word.==`、`Word.hashCode`、`Word.copyWith` 包含新字段
    - _需求：1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8_

  - [ ] 1.2 为 Word 模型编写属性测试（序列化往返 + 相等性）
    - **Property 1: Word 序列化往返一致性**
    - **Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 1.7**
    - **Property 2: Word 相等性包含新增字段**
    - **Validates: Requirements 1.8**
    - 在 `test/domain/word_test.dart` 中使用 `glados` 编写，最少 100 次迭代
    - 注释格式：`// Feature: ogden-survival-rebuild, Property 1: Word 序列化往返一致性`

  - [x] 1.3 实现 GoldenWordsDataService，内置黄金18词静态数据
    - 新建 `lib/domain/golden_words_data_service.dart`
    - 定义 `goldenWords` 常量集合（18个动词）
    - 为每个黄金词内置至少 3 个 `WordCombination`（高频词块）和至少 3 个 `advancedReplacements`（可替代高级词）
    - 实现 `static List<Word> enrich(List<Word> words)` 方法：为黄金词注入数据，非黄金词保持不变
    - 实现 `static List<WordCombination> getCombinations(String word)` 和 `static List<String> getAdvancedReplacements(String word)` 辅助方法
    - _需求：2.1, 2.2, 2.3, 2.4, 2.5_

  - [ ] 1.4 为 GoldenWordsDataService 编写属性测试
    - **Property 3: enrich 正确标记黄金词且不修改非黄金词**
    - **Validates: Requirements 2.3, 2.4**
    - **Property 4: 黄金词数据完整性不变量**
    - **Validates: Requirements 2.1, 2.2**
    - 在 `test/domain/golden_words_data_service_test.dart` 中编写

  - [x] 1.5 将 GoldenWordsDataService 接入 allWordsProvider
    - 修改 `lib/providers/word_providers.dart` 中的 `allWordsProvider`：在返回词汇列表前调用 `GoldenWordsDataService.enrich(words)`
    - 确保现有 `filteredWordsProvider` 和其他依赖 `allWordsProvider` 的 Provider 正常工作
    - _需求：2.3_

- [ ] 2. 检查点一：确保所有测试通过，数据层功能正常
  - 运行 `flutter test test/domain/`，确保所有测试通过，向用户汇报结果

- [-] 3. 模块二：冷启动评估界面

  - [x] 3.1 实现 AssessmentNotifier 和 assessmentProvider
    - 新建 `lib/providers/assessment_provider.dart`
    - 定义 `AssessmentState`（isCompleted, sampleWords, knownWords, currentIndex, isSettling）
    - 实现 `AssessmentNotifier extends AsyncNotifier<AssessmentState>`：
      - `build()`：从 SharedPreferences 读取 `assessment_completed` 键，若为 true 则 `isCompleted = true`
      - `initSample(List<Word> allWords)`：随机抽取 20 个单词，初始化评估状态
      - `swipeRight(String word)`：记录为"认识"，currentIndex++
      - `swipeLeft()`：currentIndex++（不认识，不记录）
      - `completeAssessment()`：将认识的单词批量写入 SRS（masteryLevel=1），写入 SharedPreferences `assessment_completed=true`，设置 isCompleted=true
      - `computeMasteryBase(int knownCount)`：返回 `min(knownCount * 15, 850)`
    - _需求：3.1, 3.2, 3.3, 3.4, 3.5, 3.8, 10.1, 10.2_

  - [ ] 3.2 为 AssessmentNotifier 编写属性测试
    - **Property 5: 评估结果批量 SRS 初始化**
    - **Validates: Requirements 3.8, 10.2**
    - **Property 6: 掌握基数计算正确性**
    - **Validates: Requirements 3.6**
    - **Property 10: 评估抽样完整性**
    - **Validates: Requirements 3.3**
    - 在 `test/providers/assessment_provider_test.dart` 中编写

  - [x] 3.3 实现 InitialAssessmentScreen — 卡片滑动阶段
    - 新建 `lib/presentation/screens/initial_assessment_screen.dart`
    - 严格按照 `ui-design/新手冷启动.html` 实现：
      - 背景色 `AppColors.paperCream`，顶部 AppBar（关闭按钮 + 居中标题 "Basic English"）
      - 细线进度条（黑色填充）+ "N / 20 Words" 标签（全大写，label-caps 样式）
      - 卡片堆叠：前景卡片（白色，圆角，阴影）+ 背景卡片（scale 0.95，下移，透明度 0.8）
      - 卡片内容：仅显示英文单词，EB Garamond 大字号（displaySmall 或更大）
      - 拖拽手势：GestureDetector 实现 onHorizontalDragUpdate/End，拖拽时旋转卡片，左滑显示红色 "Unseen" 标签，右滑显示绿色 "Known" 标签（随拖拽距离渐显）
      - 滑出动画：AnimationController，translateX(±500) + rotate(±30°) + opacity 0，400ms
      - 底部按钮行：左侧"Unseen"（圆形，白底黑边，红色 × 图标）+ 右侧"Known"（圆形，黑底白字，白色 ✓ 图标）
    - _需求：3.3, 3.4, 3.5, 3.9_

  - [x] 3.4 实现 InitialAssessmentScreen — 结算页面
    - 在同一文件中实现结算页（当 isSettling=true 时切换显示）
    - 严格按照 `ui-design/新手评估结算.html` 实现：
      - 标题 "You're off to a great start!"，EB Garamond，淡入上移动画（delay 0.2s）
      - SVG 圆环进度图：使用 `CustomPaint` 绘制，金色渐变（harvestGold → spiceAmber），带发光效果（BoxShadow 模拟），顺时针填充动画（2s，cubic-bezier(0.22, 1, 0.36, 1)）
      - 圆环内：数字计数器（TweenAnimationBuilder 从 0 动画到目标值，ease-out-expo），下方 "Words\nMastered" 标签
      - 说明文案：灰色，关键数字黑色加粗，淡入动画（delay 1.2s）
      - 按钮："Enter Survival Arsenal"，黑底白字，全宽，hover/press 变 spiceAmber，右侧箭头图标
    - 点击按钮调用 `assessmentNotifier.completeAssessment()`，完成后导航至 AppShell
    - _需求：3.6, 3.7, 3.8_

  - [x] 3.5 在 main.dart 中接入冷启动评估路由
    - 修改 `lib/main.dart`：在 `OgdenApp.build` 中监听 `assessmentProvider`
    - 若 `isCompleted = false`，显示 `InitialAssessmentScreen`；否则显示 `AppShell`
    - 使用 `AnimatedSwitcher` 或 `Navigator` 实现平滑过渡
    - _需求：3.1, 3.2_

- [ ] 4. 检查点二：确保冷启动评估流程完整可用
  - 确保所有测试通过，向用户汇报结果

- [ ] 5. 模块二：首页改造（进度点阵墙 + 黄金18词入口）

  - [ ] 5.1 实现 ProgressDotMatrix Widget
    - 新建 `lib/presentation/widgets/progress_dot_matrix.dart`
    - 使用 `CustomPainter` 绘制 25×34 方格矩阵（850 个格子），每格约 10×10px，间距 1px
    - 颜色规则：masteryLevel=0 或无记录 → 灰色（`AppColors.surfaceContainerHighest`）；masteryLevel 1-4 → 绿色（`AppColors.forestGreen`）；masteryLevel=5 → 金色（`AppColors.harvestGold`）
    - 使用 `RepaintBoundary` 包裹，避免整体重绘
    - 实现点击检测：`GestureDetector.onTapDown` 计算点击坐标对应的单词索引，通过 `OverlayEntry` 显示悬浮气泡（单词 + 中文释义）
    - _需求：4.1, 4.2, 4.3, 4.4, 4.5, 4.6_

  - [ ] 5.2 为 ProgressDotMatrix 编写属性测试
    - **Property 9: 点阵墙掌握数量统计一致性**
    - **Validates: Requirements 4.7**
    - 在 `test/widgets/progress_dot_matrix_test.dart` 中编写

  - [ ] 5.3 改造 HomeScreen，集成点阵墙和黄金18词 Banner
    - 修改 `lib/presentation/screens/home_screen.dart`
    - 在词汇列表上方新增两个区域：
      1. **进度点阵墙区域**：显示 `ProgressDotMatrix`，上方显示 "已掌握 X / 850" 统计文字
      2. **黄金18词 Banner**：醒目的横幅按钮，显示 "⚡ 黄金18词核心实验室" 文案，点击跳转 `GoldenWordsScreen`
    - Banner 样式：深色背景（`AppColors.stoneBlack`），金色文字（`AppColors.harvestGold`），圆角，带右箭头图标
    - 使用 `CustomScrollView` + `SliverList` 重构页面布局，支持点阵墙和词汇列表一起滚动
    - _需求：4.1, 4.7, 5.1, 5.2_

  - [ ] 5.4 实现 GoldenWordsScreen
    - 新建 `lib/presentation/screens/golden_words_screen.dart`
    - 页面顶部：简短说明文案（"18个核心动词，掌握它们就能用小词说大话"）
    - 列表展示全部 18 个黄金词：每条显示单词（大字）、中文释义、词块数量（如 "8 个词块"）
    - 点击某个黄金词跳转至 `WordDetailScreen`
    - _需求：5.3, 5.4, 5.5_

- [ ] 6. 模块三：单词详情页改造

  - [ ] 6.1 改造 WordDetailScreen，新增降维大杀器版块
    - 修改 `lib/presentation/screens/word_detail_screen.dart`
    - 将英文释义（`en` 字段）的字号降为 `bodyMedium`，颜色改为 `onSurfaceVariant`（降低视觉权重）
    - 在同义词版块之后新增"降维大杀器"版块（条件显示：`word.advancedReplacements.isNotEmpty`）：
      - 版块标题："降维大杀器 🔥"
      - 内容：`Wrap` + `Chip` 组件列表，每个 Chip 显示一个可替代的高级词汇
      - Chip 样式：spiceAmber 色系
    - 将 `_WordCard` 的 `SingleChildScrollView` 改为 `CustomScrollView` + `SliverList` 布局
    - _需求：6.1, 6.2, 6.3, 6.8_

  - [ ] 6.2 在 WordDetailScreen 新增万能词块实验室版块
    - 在"降维大杀器"版块之后新增"万能词块实验室"版块（条件显示：`word.isGolden18`）
    - 新建 `lib/presentation/widgets/word_combination_tile.dart`：
      - 显示词块短语（大字，加粗）、中文释义、英文例句、例句中文翻译
      - 右侧独立 TTS 播放按钮（调用 `ttsNotifierProvider.notifier.speak(combination.phrase)`）
      - 播放中显示旋转动画图标
    - 在词块实验室版块中使用 `SliverList` 展示所有 `WordCombination`
    - _需求：6.4, 6.5, 6.6, 6.7_

- [ ] 7. 检查点三：确保所有测试通过，详情页功能正常
  - 确保所有测试通过，向用户汇报结果

- [ ] 8. 模块三：Quiz 新增生存降维题型

  - [ ] 8.1 定义 SurvivalQuizQuestion 模型和预设题库
    - 新建 `lib/domain/survival_quiz_data.dart`
    - 定义 `SurvivalQuizQuestion` 类（scenarioCn, options, correctIndex, explanation）
    - 内置至少 10 道预设题目，覆盖酒店、餐厅、交通、海关等场景
    - 示例题目：
      - 题干："在国外住酒店，你想取消房间预订，但不会说 cancellation，应该怎么表达？"
      - 选项：A. "I want to take back my room." B. "Give me money back." C. "I do not want the room now." D. "I go away from hotel."
      - 正确答案：C，解析："do not want" 是最地道的 Ogden 降维表达
    - _需求：7.2, 7.3, 7.7_

  - [ ] 8.2 扩展 QuizEngine 支持生存降维题型
    - 修改 `lib/providers/quiz_provider.dart`
    - 在 `QuizDirection` 枚举中新增 `survival` 值
    - 在 `QuizConfig` 中新增 `survivalQuestions` 字段（可选，用于传入预设题库）
    - 在 `QuizNotifier._generateQuestions` 中处理 `survival` 题型：从预设题库随机抽取题目
    - 将 `QuizQuestion` 扩展为支持生存题型（新增 `explanation` 可选字段）
    - _需求：7.4, 7.8_

  - [ ] 8.3 为 QuizEngine 多题型生成编写属性测试
    - **Property 7: QuizEngine 多题型生成一致性**
    - **Validates: Requirements 7.4, 7.8**
    - 在 `test/providers/quiz_provider_test.dart` 中编写

  - [ ] 8.4 改造 QuizScreen，新增生存降维题型选项和答题反馈
    - 修改 `lib/presentation/screens/quiz_screen.dart`
    - 在配置页新增"生存降维"题型选项（与现有两种题型并列）
    - 新建 `lib/presentation/widgets/survival_quiz_question.dart`：
      - 题干区域：中文场景描述，使用 Card 包裹，背景色略深
      - 选项按钮：与现有样式一致
    - 答题反馈增强：
      - 答对：绿色高亮 + `HapticFeedback.lightImpact()`
      - 答错：红色高亮 + `HapticFeedback.mediumImpact()` + 展示 `explanation` 解析文字
    - _需求：7.1, 7.5, 7.6_

- [ ] 9. 检查点四：确保所有测试通过，Quiz 功能正常
  - 确保所有测试通过，向用户汇报结果

- [ ] 10. 模块四：AI 生存外挂预留

  - [ ] 10.1 定义 AIService 抽象类和 MockAIService 实现
    - 新建 `lib/domain/ai_service.dart`：定义 `abstract class AIService`，包含 `translateToOgden(String input)` 和 `validateOgden(String text)` 两个抽象方法
    - 新建 `lib/data/mock_ai_service.dart`：实现 `MockAIService`
      - `translateToOgden`：返回预设的 Mock 翻译结果（根据输入关键词匹配）
      - `validateOgden`：将输入文本按空格分词，过滤出不在 850 词词表中的单词列表
    - 新建 `lib/data/http_ai_service.dart`：实现 `HttpAIService` 骨架，包含 `baseUrl`、`apiKey`、`headers`、`requestBody` 占位符注释，标明接入 DeepSeek/Claude 的位置
    - _需求：8.1, 8.2, 8.3, 8.4, 8.5_

  - [ ] 10.2 创建 aiProvider，通过 Riverpod 注入 AIService
    - 新建 `lib/providers/ai_provider.dart`
    - 定义 `aiServiceProvider`：默认返回 `MockAIService` 实例
    - 添加注释说明如何切换为 `HttpAIService`
    - _需求：8.6_

  - [ ] 10.3 为 MockAIService.validateOgden 编写属性测试
    - **Property 8: MockAIService validateOgden 正确性**
    - **Validates: Requirements 8.4**
    - 在 `test/data/mock_ai_service_test.dart` 中编写

  - [ ] 10.4 定义生存场景对话数据模型和预设脚本
    - 新建 `lib/domain/survival_scenario.dart`：定义 `SurvivalScenario`、`DialogTurn` 数据类
    - 新建 `lib/data/survival_scenarios_data.dart`：内置至少 3 个预设场景脚本
      - 场景一：海关入境（Customs）
      - 场景二：酒店入住（Hotel Check-in）
      - 场景三：餐厅点餐（Restaurant Order）
    - 每个场景包含 5-8 轮对话，每轮用户回合提供 3 个选项
    - _需求：9.3, 9.4, 9.5, 9.6_

  - [ ] 10.5 实现 SurvivalSimulationScreen
    - 新建 `lib/presentation/screens/survival_simulation_screen.dart`
    - 场景选择器：顶部横向滚动的场景 Chip 列表（海关/酒店/餐厅）
    - 聊天 UI：`ListView.builder` 展示对话气泡
      - AI 角色（左侧）：圆角气泡，`surfaceContainerLow` 背景
      - 用户（右侧）：圆角气泡，`stoneBlack` 背景，白色文字
    - 底部用户选项区：3 个选项按钮，点击后作为用户发言加入对话，并推进脚本
    - 调用 `aiServiceProvider.validateOgden` 校验用户选项，对非 Ogden 词高亮标注
    - 对话完成时显示完成提示 SnackBar 和场景总结 BottomSheet
    - 在 AI 响应位置添加注释：`// TODO: Replace with real AI response via HttpAIService`
    - _需求：9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7, 9.8, 9.9, 9.10_

  - [ ] 10.6 在 AppShell 中新增"对话"Tab
    - 修改 `lib/main.dart`：在底部导航栏新增第四个 Tab（"对话"，图标 `Icons.chat_bubble_outline`）
    - 将 `SurvivalSimulationScreen` 加入 `IndexedStack`
    - 原有 Tab 顺序：首页 / 收藏 / 进度 / 对话 / 设置
    - _需求：9.1_

- [ ] 11. 最终检查点：确保所有测试通过，完整功能验收
  - 运行 `flutter test`，确保所有测试通过
  - 确认五个 Tab 均可正常导航
  - 确认冷启动评估 → 结算 → 主界面完整流程
  - 向用户汇报最终结果

---

## 备注

- 标有 `*` 的子任务为可选测试任务，可跳过以加快 MVP 进度
- 每个任务均引用了具体的需求编号，便于追溯
- 属性测试使用项目已引入的 `glados` 包，每个属性最少运行 100 次迭代
- 单元测试关注具体示例和边界条件，属性测试关注普遍性质，两者互补
- `ui-design/` 目录中的 HTML 原型是冷启动界面的权威视觉参考，实现时须严格遵循
