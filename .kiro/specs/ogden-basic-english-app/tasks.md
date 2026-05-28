# 实现计划：Ogden Basic English App（全功能版）

## 概述

基于已批准的需求和设计文档，将功能拆解为以下增量实现步骤。每个任务均可独立执行，后续任务在前序任务基础上构建，最终将所有组件串联为完整应用。

技术栈：Flutter + Riverpod 3 + GoRouter + SharedPreferences + flutter_tts + glados（属性测试）

---

## 任务

- [x] 1. 初始化 Flutter 项目结构与核心依赖
  - 创建 Flutter 项目，配置 `pubspec.yaml`，添加依赖：`flutter_riverpod`、`riverpod_annotation`、`riverpod_generator`、`go_router`、`shared_preferences`、`flutter_tts`、`build_runner`、`glados`（dev）
  - 创建目录结构：`lib/data/`、`lib/domain/`、`lib/presentation/screens/`、`lib/presentation/widgets/`、`lib/providers/`
  - 将 850 词 JSON 数据文件放置于 `assets/data/words.json`，在 `pubspec.yaml` 中注册 assets
  - 配置 Material 3 主题（主色调 Indigo，支持深色/浅色模式）
  - _需求：7.1_

- [x] 2. 实现数据模型与 JSON 解析
  - [x] 2.1 实现 `Word`、`WordFilter`、`SRSEntry`、`AppSettings` 数据类
    - 编写 `lib/domain/word.dart`：`Word`（含 `ipa` 字段）、`WordFilter`
    - 编写 `lib/domain/srs_entry.dart`：`SRSEntry`（含 `fromJson`、`toJson`、`copyWith`）
    - 编写 `lib/domain/app_settings.dart`：`AppSettings`（含 `fromJson`、`toJson`）
    - _需求：1.1, 2.1, 8.4, 9.1_

  - [ ]* 2.2 为 Word JSON 序列化编写属性测试
    - **属性 1：Word JSON 序列化往返一致性**
    - **Validates: Requirements 7.1, 7.2**
    - `// Feature: ogden-basic-english-app, Property 1: Word JSON round-trip`

  - [ ]* 2.3 为 SRSEntry JSON 序列化编写属性测试
    - **属性 9：SRSEntry JSON 序列化往返一致性**
    - **Validates: Requirements 9.4**
    - `// Feature: ogden-basic-english-app, Property 9: SRSEntry JSON round-trip`

  - [ ]* 2.4 为 AppSettings JSON 序列化编写属性测试
    - **属性 13：AppSettings JSON 序列化往返一致性**
    - **Validates: Requirements 8.4, 8.5**
    - `// Feature: ogden-basic-english-app, Property 13: AppSettings JSON round-trip`

  - [ ]* 2.5 为数据类编写单元测试
    - 测试 `Word.fromJson` 边界条件：空同义词列表、缺失 `ipa` 字段
    - 测试 `SRSEntry.copyWith` 的字段更新正确性
    - 测试 `AppSettings` 默认值

- [x] 3. 实现数据层（Repository）
  - [x] 3.1 实现 `AssetsWordDataSource`
    - 编写 `lib/data/assets_word_data_source.dart`
    - 从 `assets/data/words.json` 加载并解析全量词汇数据
    - 实现错误处理：加载失败时抛出自定义异常
    - _需求：7.2, 7.3_

  - [x] 3.2 实现 `LocalStorageDataSource`
    - 编写 `lib/data/local_storage_data_source.dart`
    - 使用 SharedPreferences 实现收藏集合的读写（JSON 编码 `Set<String>`）
    - 使用 SharedPreferences 实现学习进度（`studiedWords`、`streakDays`、`lastStudyDate`）的读写
    - 使用 SharedPreferences 实现 SRS 数据（`Map<String, SRSEntry>`）的读写（JSON 编码）
    - 使用 SharedPreferences 实现 `AppSettings` 的读写（JSON 编码）
    - _需求：5.5, 6.4, 8.5, 9.4_

  - [x] 3.3 实现 `WordRepositoryImpl`
    - 编写 `lib/data/word_repository_impl.dart`，实现 `WordRepository` 接口
    - 组合 `AssetsWordDataSource` 和 `LocalStorageDataSource`
    - 实现 `getWordsByCategory`、`searchWords` 过滤逻辑
    - 实现 `getSRSData`、`saveSRSData`、`getSettings`、`saveSettings`
    - _需求：1.2, 1.3, 9.4_

  - [ ]* 3.4 为分类筛选编写属性测试
    - **属性 2：分类筛选结果一致性**
    - **Validates: Requirements 1.2**
    - `// Feature: ogden-basic-english-app, Property 2: category filter consistency`

  - [ ]* 3.5 为搜索过滤编写属性测试
    - **属性 3：搜索过滤结果包含性**
    - **Validates: Requirements 1.3**
    - `// Feature: ogden-basic-english-app, Property 3: search filter containment`

  - [ ]* 3.6 为收藏持久化编写属性测试
    - **属性 4：收藏操作往返一致性**
    - **Validates: Requirements 5.5**
    - `// Feature: ogden-basic-english-app, Property 4: favorites persistence round-trip`

- [ ] 4. 检查点 — 确保所有测试通过，如有疑问请告知用户

- [x] 5. 实现 SRS 引擎与 Provider
  - [x] 5.1 实现 SRS 算法核心逻辑
    - 编写 `lib/domain/srs_engine.dart`
    - 实现 `computeNextReviewDate(int masteryLevel)` → 按简化 SM-2 规则返回下次复习日期字符串
    - 实现 `applyKnown(SRSEntry entry)` → 提升等级，计算下次复习日期
    - 实现 `applyUnknown(SRSEntry entry)` → 重置等级为 0，下次复习日期设为今日
    - 实现 `isDue(SRSEntry entry)` → 判断是否到期
    - _需求：9.2, 9.3, 9.8_

  - [ ]* 5.2 为 SRS 认识操作编写属性测试
    - **属性 10：SRS 认识操作掌握等级单调递增性**
    - **Validates: Requirements 9.2**
    - `// Feature: ogden-basic-english-app, Property 10: SRS known monotonic increase`

  - [ ]* 5.3 为 SRS 不认识操作编写属性测试
    - **属性 11：SRS 不认识操作重置正确性**
    - **Validates: Requirements 9.3**
    - `// Feature: ogden-basic-english-app, Property 11: SRS unknown reset correctness`

  - [x] 5.4 实现 `SRSNotifier`
    - 编写 `lib/providers/srs_provider.dart`
    - 实现 `build`（从 SharedPreferences 加载 SRS 数据）
    - 实现 `recordKnown`、`recordUnknown`（调用 SRS 引擎，持久化保存）
    - 实现 `getDueWords`、`getDueCount`（筛选到期词汇，未出现在 SRS 数据中的词视为到期）
    - _需求：9.1, 9.4, 9.5, 9.6, 9.7_

  - [ ]* 5.5 为 SRS 到期筛选编写属性测试
    - **属性 12：SRS 到期词汇筛选正确性**
    - **Validates: Requirements 9.5, 9.6**
    - `// Feature: ogden-basic-english-app, Property 12: SRS due words filter correctness`

- [x] 6. 实现设置与 TTS Provider
  - [x] 6.1 实现 `SettingsNotifier`
    - 编写 `lib/providers/settings_provider.dart`
    - 实现 `build`（从 SharedPreferences 加载设置）
    - 实现 `setTTSLanguage`、`setFlashcardAutoPlay`（更新并持久化）
    - _需求：8.4, 8.5_

  - [x] 6.2 实现 `TTSNotifier`
    - 编写 `lib/providers/tts_provider.dart`
    - 在 `build` 中初始化 `FlutterTts`，检测可用性，设置语速（0.5）和语言
    - 实现 `speak(word)`（播放发音，更新 `isPlaying` 状态）
    - 实现 `stop()`（停止播放）
    - 实现 `setLanguage(code)`（切换发音语言）
    - 监听 `SettingsNotifier` 的语言变化，自动调用 `setLanguage`
    - TTS 不可用时将 `isAvailable = false`，所有操作静默失败
    - _需求：8.1, 8.2, 8.3, 8.4, 8.5_

  - [ ]* 6.3 为 TTS 状态编写单元测试
    - 测试 TTS 不可用时 `isAvailable = false`
    - 测试播放完成后 `isPlaying` 重置为 false

- [x] 7. 实现核心 Riverpod Providers（词汇、收藏、进度）
  - [x] 7.1 实现词汇数据 Providers
    - 编写 `lib/providers/word_providers.dart`
    - 实现 `wordRepositoryProvider`、`allWordsProvider`、`filteredWordsProvider`
    - 使用 `@riverpod` 注解，运行 `build_runner` 生成代码
    - _需求：1.1, 1.2, 1.3_

  - [x] 7.2 实现 `FavoritesNotifier`
    - 编写 `lib/providers/favorites_provider.dart`
    - 实现 `build`（从 SharedPreferences 加载）、`toggle`（添加/移除收藏）
    - _需求：2.4, 2.5, 5.1, 5.5_

  - [x] 7.3 实现 `ProgressNotifier`
    - 编写 `lib/providers/progress_provider.dart`
    - 实现 `markStudied`（更新已学习单词集合）、`updateStreak`（计算连续学习天数）
    - Streak 逻辑：lastStudyDate 与今日相差 > 1 天则重置为 0，相差 1 天则 +1，当日已记录则不变
    - _需求：6.1, 6.2, 6.3, 6.4, 6.5_

  - [ ]* 7.4 为学习进度编写属性测试
    - **属性 7：学习进度单调递增性**
    - **Validates: Requirements 6.1**
    - `// Feature: ogden-basic-english-app, Property 7: progress monotonic increase`

  - [ ]* 7.5 为 Streak 重置编写属性测试
    - **属性 8：Streak 重置正确性**
    - **Validates: Requirements 6.5**
    - `// Feature: ogden-basic-english-app, Property 8: streak reset correctness`

- [ ] 8. 检查点 — 确保所有测试通过，如有疑问请告知用户

- [x] 9. 实现 Flashcard 功能（含 SRS 集成与 TTS 自动播放）
  - [x] 9.1 实现 `FlashcardNotifier`
    - 编写 `lib/providers/flashcard_provider.dart`
    - 实现牌组初始化（随机打乱，支持 `srsMode` 仅加载到期词汇）
    - 实现 `flip`、`markKnown`（调用 `SRSNotifier.recordKnown`）、`markUnknown`（调用 `SRSNotifier.recordUnknown`）
    - 所有卡片处理完毕时将 `isComplete` 置为 true，并调用 `ProgressNotifier.markStudied`
    - _需求：3.1, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8, 9.2, 9.3, 9.6_

  - [ ]* 9.2 为 Flashcard 牌组完整性编写属性测试
    - **属性 5：Flashcard 牌组完整性**
    - **Validates: Requirements 3.6**
    - `// Feature: ogden-basic-english-app, Property 5: flashcard deck completeness`

  - [x] 9.3 实现 `FlashcardScreen` 和 `FlashcardWidget`
    - 编写 `lib/presentation/screens/flashcard_screen.dart`
    - 实现 3D 翻转动画（AnimationController + Transform）
    - 正面显示英文单词和 IPA 音标，背面显示中文释义、英文释义、例句
    - 翻转后显示"认识"/"不认识"按钮
    - 正面展示时，若设置中 `flashcardAutoPlay = true`，自动调用 `TTSNotifier.speak`
    - 本轮结束后显示结果统计（总数、认识数、不认识数）
    - _需求：3.2, 3.3, 3.4, 3.5, 3.6, 3.8_

- [x] 10. 实现 Quiz 测验功能（双向模式）
  - [x] 10.1 实现 `QuizNotifier`（双向模式）
    - 编写 `lib/providers/quiz_provider.dart`
    - 实现 `QuizConfig`（含 `direction: QuizDirection`）
    - `enToZh` 模式：题目为英文单词，选项为 4 个中文释义
    - `zhToEn` 模式：题目为中文释义，选项为 4 个英文单词
    - 实现 `answer`（记录答案、判断正误）、`next`（切换下一题）
    - 测验结束时调用 `ProgressNotifier.markStudied`
    - _需求：4.1, 4.2, 4.3, 4.4, 4.5, 4.7_

  - [ ]* 10.2 为测验选项唯一性编写属性测试
    - **属性 6：测验选项唯一性与正确性**
    - **Validates: Requirements 4.1, 4.2**
    - `// Feature: ogden-basic-english-app, Property 6: quiz options uniqueness`

  - [x] 10.3 实现 `QuizScreen`（含方向选择）
    - 编写 `lib/presentation/screens/quiz_screen.dart`
    - 开始前显示题目数量选择（10 / 20 / 50 题）和题目方向选择（看英文选中文 / 看中文选英文）
    - 显示题目和 4 个选项按钮
    - 选择后立即高亮正确答案（绿色）和错误答案（红色）
    - 测验结束页显示得分和错题列表，提供"复习错题"按钮（跳转 Flashcard 模式）
    - _需求：4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7_

- [ ] 11. 检查点 — 确保所有测试通过，如有疑问请告知用户

- [x] 12. 实现例句高亮 Widget
  - [x] 12.1 实现 `HighlightedExampleText` Widget
    - 编写 `lib/presentation/widgets/highlighted_example_text.dart`
    - 使用 `RichText` + `TextSpan` 实现例句分词与高亮
    - 实现词干匹配逻辑（去除 -s、-ed、-ing、-er、-est 后缀后与目标单词比较，大小写不敏感）
    - 高亮颜色使用分类颜色映射（op/gt/pt/qg/qo 对应不同颜色）
    - 无匹配时正常显示例句
    - _需求：2.7, 2.8_

  - [ ]* 12.2 为例句高亮编写单元测试
    - 测试目标单词本身被高亮
    - 测试 -s、-ed、-ing 变形被高亮
    - 测试无匹配时不高亮
    - 测试大小写不敏感匹配

- [x] 13. 实现首页与词汇浏览
  - [x] 13.1 实现 `HomeScreen`
    - 编写 `lib/presentation/screens/home_screen.dart`
    - 顶部搜索栏（实时过滤）
    - 分类筛选 Chip 行（全部 / op / gt / pt / qg / qo，显示各分类词汇数量）
    - 词汇列表（`ListView.builder`），每条显示单词、分类标签、中文释义摘要
    - 显示"今日待复习"数量徽章（`DueCountBadge`，来自 `SRSNotifier.getDueCount`）
    - 底部导航栏（首页 / 收藏 / 进度 / 设置）
    - _需求：1.1, 1.2, 1.3, 1.4, 1.5, 6.6, 9.5_

  - [x] 13.2 实现 `WordListTile` 和 `CategoryFilterChip` Widget
    - 编写 `lib/presentation/widgets/word_list_tile.dart`
    - 编写 `lib/presentation/widgets/category_filter_chip.dart`
    - _需求：1.1, 1.5_

- [x] 14. 实现单词详情页（含 TTS 与例句高亮）
  - [x] 14.1 实现 `WordDetailScreen`
    - 编写 `lib/presentation/screens/word_detail_screen.dart`
    - 显示单词完整信息（英文、IPA 音标、分类、中文释义、英文释义、例句及翻译、同义词）
    - 音标旁显示 `TTSButton`（`TTSNotifier.isAvailable` 为 false 时隐藏）
    - 点击 `TTSButton` 调用 `TTSNotifier.speak`，播放中显示动画状态
    - 例句使用 `HighlightedExampleText` Widget 渲染（目标单词高亮）
    - 同义词列表为空时隐藏该区域
    - 右上角收藏按钮（已收藏/未收藏状态切换）
    - 底部"上一个"/"下一个"导航按钮
    - _需求：2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8, 8.1, 8.2, 8.3_

- [x] 15. 实现收藏页（含 SRS 进度与快捷入口）
  - [x] 15.1 实现 `FavoritesScreen`（增强版）
    - 编写 `lib/presentation/screens/favorites_screen.dart`
    - 显示已收藏单词列表，每条显示单词、中文释义和 `SRSLevelBadge`（掌握等级 0–5）
    - 空列表时显示引导提示
    - 支持滑动删除取消收藏
    - 点击跳转单词详情页
    - 页面顶部或底部提供"Flashcard 复习"和"Quiz 测验"按钮，仅对收藏词汇进行练习
    - _需求：5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7_

- [x] 16. 实现进度页与设置页
  - [x] 16.1 实现 `ProgressScreen`
    - 编写 `lib/presentation/screens/progress_screen.dart`
    - 显示已学习单词数 / 850 的圆形进度环（`ProgressRing` Widget）
    - 显示连续学习天数徽章（`StreakBadge` Widget）
    - 显示当日学习完成状态
    - 显示"今日待复习"数量（来自 `SRSNotifier.getDueCount`）
    - 提供"开始复习到期词汇"按钮（跳转 Flashcard SRS 模式）
    - _需求：6.1, 6.2, 6.3, 6.6, 9.5, 9.6, 9.7_

  - [x] 16.2 实现 `SettingsScreen`
    - 编写 `lib/presentation/screens/settings_screen.dart`
    - 提供 TTS 语言切换（美式 en-US / 英式 en-GB），调用 `SettingsNotifier.setTTSLanguage`
    - 提供 Flashcard 自动播放发音开关，调用 `SettingsNotifier.setFlashcardAutoPlay`
    - _需求：8.4, 8.5, 3.8_

- [x] 17. 配置路由与应用入口
  - [x] 17.1 配置 GoRouter
    - 编写 `lib/router.dart`，注册所有路由（`/`、`/word/:id`、`/flashcard`、`/quiz`、`/favorites`、`/progress`、`/settings`）
    - 实现路由参数传递（单词 ID、FlashcardConfig、QuizConfig）
    - _需求：1.4_

  - [x] 17.2 配置应用入口
    - 编写 `lib/main.dart`，使用 `ProviderScope` 包裹应用
    - 配置 Material 3 主题（Indigo 主色调，深色/浅色模式）
    - 集成 GoRouter
    - _需求：7.2, 7.3_

- [x] 18. 错误处理与边界条件
  - 实现全局错误处理：assets 加载失败时显示错误页面和重试按钮
  - 实现词汇数量不足时的 Quiz 降级逻辑（少于 4 个词时减少选项数）
  - 实现 SharedPreferences 读写失败时的内存降级逻辑
  - 实现 SRS 数据损坏时的降级逻辑（使用空 Map，所有词视为未复习）
  - _需求：7.3, 4.1, 9.4_

- [x] 19. 最终检查点 — 确保所有测试通过，完整运行应用验证核心流程

---

## 备注

- 标有 `*` 的子任务为可选测试任务，可跳过以加快 MVP 进度
- 每个任务均引用了具体需求条目，便于追溯
- 属性测试使用 `glados` 库，每个属性至少运行 100 次迭代
- 单元测试使用 Flutter 内置 `flutter_test` 框架
- 运行 `dart run build_runner build` 生成 Riverpod 3 代码
- TTS 功能在模拟器上可能受限，建议在真机上测试
