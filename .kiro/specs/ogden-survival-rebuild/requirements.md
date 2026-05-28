# 需求文档

## 简介

本次重构将现有的 Ogden 850 基础英语背单词 App 改造为面向"出国旅游/生存者"和"英语放弃者"的**极简生存武器库**。核心理念是"用小词说大话"——通过词块组合力和高情绪价值（成就感设计），让用户在最短时间内掌握能够应对真实生存场景的英语表达能力。

重构分为四个模块：
1. **底层数据结构重构**：扩展 Word 模型，新增黄金18词、词块搭配、降维替换词和生存句式字段
2. **UI/UX 重塑**：新手冷启动评估界面 + 首页进度点阵墙 + 黄金18词实验室入口
3. **核心功能页面微调**：单词详情页新增降维大杀器版块 + Quiz 新增生存降维题型
4. **AI 生存外挂预留**：AIService 接口骨架 + 生存对话模拟 Tab

---

## 词汇表

- **App**：本 Flutter 移动应用（ogden_app）
- **Word（单词）**：Ogden's Basic English 850 词中的一个词条
- **GoldenWord（黄金词）**：18 个核心动词之一（make, get, give, take, come, go, send, put, seem, let, keep, have, do, be, say, see, know, think）
- **WordCombination（词块）**：由黄金词构成的高频短语搭配，包含短语、中文释义、英文例句和例句中文翻译
- **AdvancedReplacement（降维替换词）**：某个 Ogden 词可以替代的高级英语词汇（如 "get" 可替代 "obtain"）
- **SurvivalPhrase（生存句式）**：针对真实出行场景的极简英语句式
- **GoldenWordsDataService**：为黄金18词注入词块和降维替换词数据的服务类
- **InitialAssessmentScreen（冷启动评估界面）**：首次打开 App 时的 Tinder 式单词滑动评估界面
- **DashboardScreen（首页）**：改造后的首页，包含进度点阵墙和黄金18词入口
- **ProgressDotMatrix（进度点阵墙）**：25×34 微型方格矩阵，可视化展示 850 词的掌握状态
- **GoldenWordsScreen（黄金18词实验室）**：专门展示黄金18词及其词块搭配的页面
- **WordDetailScreen（单词详情页）**：展示单词完整信息的页面，新增降维大杀器和词块实验室版块
- **SurvivalQuiz（生存降维测验）**：以中文生存场景为题干的新题型
- **AIService（AI 服务）**：提供极简降维翻译和 850 词合规性校验的抽象服务接口
- **SurvivalSimulationScreen（生存对话模拟页）**：模拟海关、点餐等场景的聊天式对话界面
- **SRS**：Spaced Repetition System，间隔重复系统
- **SharedPreferences**：Flutter 本地键值存储

---

## 需求

### 需求 1：Word 数据模型扩展

**用户故事：** 作为开发者，我希望扩展 Word 数据模型，以便支持词块搭配、降维替换词和生存句式等新字段。

#### 验收标准

1. THE Word_Model SHALL 新增 `isGolden18` 布尔字段，标识该词是否属于黄金18核心动词（make, get, give, take, come, go, send, put, seem, let, keep, have, do, be, say, see, know, think）。
2. THE Word_Model SHALL 新增 `combinations` 字段，类型为 `List<WordCombination>`，存储该词的高频词块搭配列表，默认为空列表。
3. THE Word_Model SHALL 新增 `advancedReplacements` 字段，类型为 `List<String>`，存储该词可替代的高级英语词汇列表，默认为空列表。
4. THE Word_Model SHALL 新增 `survivalPhrases` 字段，类型为 `List<String>`，存储该词相关的生存场景极简句式，默认为空列表。
5. THE WordCombination_Model SHALL 包含四个字段：`phrase`（词块短语，如 "put off"）、`meaning`（中文释义）、`exampleEn`（英文例句）、`exampleCn`（例句中文翻译）。
6. WHEN 从 JSON 反序列化 Word 对象，THE Word_Model SHALL 正确解析新增字段，若字段缺失则使用默认空值，不抛出异常。
7. WHEN 将 Word 对象序列化为 JSON，THE Word_Model SHALL 包含所有新增字段的数据。
8. THE Word_Model 的 `==` 运算符和 `hashCode` SHALL 将新增字段纳入比较计算。

---

### 需求 2：GoldenWordsDataService

**用户故事：** 作为学习者，我希望黄金18词拥有丰富的词块搭配数据，以便学习"用小词说大话"的表达方式。

#### 验收标准

1. THE GoldenWordsDataService SHALL 为全部 18 个黄金动词各提供至少 3 个高频词块搭配（WordCombination）。
2. THE GoldenWordsDataService SHALL 为全部 18 个黄金动词各提供至少 3 个可替代的高级英语词汇（advancedReplacements）。
3. WHEN 调用 `GoldenWordsDataService.enrich(words)` 方法，THE Service SHALL 返回一个新的词汇列表，其中黄金18词的 `isGolden18` 字段为 `true`，`combinations` 和 `advancedReplacements` 字段已填充数据。
4. WHEN 调用 `GoldenWordsDataService.enrich(words)` 方法，THE Service SHALL 不修改非黄金词的数据，非黄金词的 `isGolden18` 字段保持 `false`。
5. THE GoldenWordsDataService SHALL 以静态数据方式内置词块数据，无需网络请求。

---

### 需求 3：新手冷启动评估界面（InitialAssessmentScreen）

**用户故事：** 作为新用户，我希望通过一个有趣的滑动评估快速建立初始词汇基数，以便 App 能够了解我的英语水平并给予成就感激励。

#### 验收标准

1. WHEN 用户首次启动 App（SharedPreferences 中无评估完成标记），THE App SHALL 在进入主界面前显示 InitialAssessmentScreen。
2. WHEN 用户非首次启动 App（SharedPreferences 中已有评估完成标记），THE App SHALL 直接进入主界面，跳过评估流程。
3. THE InitialAssessmentScreen SHALL 从 850 词中随机抽取 20 个单词，以 Tinder 式卡片堆叠形式展示。
4. WHEN 用户向右滑动卡片，THE App SHALL 记录该单词为"认识"，并展示下一张卡片。
5. WHEN 用户向左滑动卡片，THE App SHALL 记录该单词为"不认识"，并展示下一张卡片。
6. WHEN 用户完成全部 20 张卡片的评估，THE App SHALL 进入结算页面，以全屏圆环进度动画展示"掌握基数"（掌握基数 = 右滑数量 × 15，最大值为 850）。
7. WHEN 结算动画播放完毕，THE App SHALL 显示掌握基数数值和鼓励文案。
8. WHEN 用户点击结算页的"开始学习"按钮，THE App SHALL 将评估完成标记写入 SharedPreferences，并将"认识"的单词批量更新 SRS 状态（masteryLevel = 1），然后跳转至主界面。
9. IF 评估过程中发生数据加载错误，THEN THE App SHALL 显示错误提示，并提供"跳过评估"按钮直接进入主界面。

---

### 需求 4：首页进度点阵墙（ProgressDotMatrix）

**用户故事：** 作为学习者，我希望在首页直观地看到 850 词的掌握全貌，以便获得持续的成就感和学习动力。

#### 验收标准

1. THE DashboardScreen SHALL 在首页显著位置展示一个 25 列 × 34 行的进度点阵墙，共 850 个微型方格，每个方格对应一个 Ogden 词汇。
2. WHEN 某个单词的 SRS 掌握等级 ≥ 1，THE ProgressDotMatrix SHALL 将对应方格显示为绿色（已掌握）。
3. WHEN 某个单词的 SRS 掌握等级 = 0 或无 SRS 记录，THE ProgressDotMatrix SHALL 将对应方格显示为灰色（未掌握）。
4. WHEN 某个单词的 SRS 掌握等级 = 5（完全掌握），THE ProgressDotMatrix SHALL 将对应方格显示为金色，以区别于普通已掌握状态。
5. WHEN 用户点击某个方格，THE App SHALL 以悬浮气泡（Tooltip 或 OverlayEntry）显示该方格对应的单词和中文释义。
6. THE ProgressDotMatrix SHALL 使用 RepaintBoundary 包裹，避免整体重绘影响页面性能。
7. THE DashboardScreen SHALL 在点阵墙上方显示已掌握单词数量和总词汇量（如"已掌握 127 / 850"）。

---

### 需求 5：黄金18词实验室入口（GoldenWordsScreen）

**用户故事：** 作为学习者，我希望有一个专门的页面学习黄金18词的词块搭配，以便快速掌握"用小词说大话"的核心能力。

#### 验收标准

1. THE DashboardScreen SHALL 在首页显著位置展示"黄金18词核心实验室"Banner 按钮。
2. WHEN 用户点击该 Banner，THE App SHALL 跳转至 GoldenWordsScreen。
3. THE GoldenWordsScreen SHALL 以列表形式展示全部 18 个黄金动词，每个词条显示单词、中文释义和词块数量。
4. WHEN 用户点击某个黄金词，THE App SHALL 跳转至该词的 WordDetailScreen，展示完整的词块实验室内容。
5. THE GoldenWordsScreen SHALL 在页面顶部显示简短的"黄金18词"理念说明文案。

---

### 需求 6：单词详情页改造（WordDetailScreen）

**用户故事：** 作为学习者，我希望在单词详情页看到该词的降维替换能力和词块搭配，以便理解"小词大用"的实际价值。

#### 验收标准

1. THE WordDetailScreen SHALL 减弱英文释义（`en` 字段）的视觉权重，使用较小字号和较低对比度颜色展示。
2. WHEN 某单词的 `advancedReplacements` 列表非空，THE WordDetailScreen SHALL 展示"降维大杀器"版块，以 Chip 组件列表形式显示所有可替代的高级词汇。
3. WHEN 某单词的 `advancedReplacements` 列表为空，THE WordDetailScreen SHALL 不显示"降维大杀器"版块。
4. WHEN 某单词的 `isGolden18` 为 `true`，THE WordDetailScreen SHALL 展示"万能词块实验室"版块，以 ListView 形式展示所有 WordCombination 词块。
5. WHEN 某单词的 `isGolden18` 为 `false`，THE WordDetailScreen SHALL 不显示"万能词块实验室"版块。
6. THE WordDetailScreen 的"万能词块实验室"版块中，每个词块条目 SHALL 显示短语、中文释义、英文例句和例句中文翻译。
7. THE WordDetailScreen 的"万能词块实验室"版块中，每个词块条目 SHALL 提供独立的 TTS 播放按钮，点击后播放该词块短语的发音。
8. THE WordDetailScreen SHALL 使用 CustomScrollView + SliverList 布局，支持长内容流畅滚动。

---

### 需求 7：Quiz 新增生存降维题型（SurvivalQuiz）

**用户故事：** 作为学习者，我希望通过真实生存场景的测验练习，掌握用 Ogden 词汇应对实际情况的能力。

#### 验收标准

1. THE QuizScreen SHALL 在测验配置页新增"生存降维"题型选项，与现有"看英文选中文"和"看中文选英文"并列。
2. THE SurvivalQuiz 题目 SHALL 以中文生存场景描述作为题干（如"在国外住酒店，你想取消房间预订，但不会说 cancellation，应该怎么表达？"）。
3. THE SurvivalQuiz 选项 SHALL 为 4 个 Ogden 词组组合的英文表达，其中一个为正确的极简表达。
4. THE QuizEngine SHALL 支持多题型，能够根据配置生成不同类型的题目（enToZh / zhToEn / survival）。
5. WHEN 用户答对生存降维题，THE App SHALL 显示绿色成功反馈动画（颜色高亮 + 震动反馈）。
6. WHEN 用户答错生存降维题，THE App SHALL 显示红色失败反馈动画（颜色高亮 + 震动反馈），并展示正确答案的场景解析。
7. THE SurvivalQuiz SHALL 内置至少 10 道预设题目，覆盖酒店、餐厅、交通、海关等常见出行场景。
8. WHEN 用户选择"生存降维"题型，THE App SHALL 从预设题库中随机抽取题目进行测验。

---

### 需求 8：AIService 接口骨架

**用户故事：** 作为开发者，我希望预留 AI 服务接口，以便未来可以快速接入 DeepSeek 或 Claude API 实现智能降维翻译功能。

#### 验收标准

1. THE AIService SHALL 定义为抽象类（abstract class），包含以下两个抽象方法：`translateToOgden(String input)` 和 `validateOgden(String text)`。
2. THE `translateToOgden` 方法 SHALL 接受任意中英文输入，返回 `Future<String>`，表示转换为 Ogden 850 词极简英语后的结果。
3. THE `validateOgden` 方法 SHALL 接受英文文本，返回 `Future<List<String>>`，表示文本中不属于 Ogden 850 词词表的单词列表。
4. THE MockAIService SHALL 实现 AIService 抽象类，提供预设的 Mock 响应，无需真实 API 调用。
5. THE HttpAIService SHALL 实现 AIService 抽象类，包含完整的 HTTP POST 请求骨架（预留 baseUrl、apiKey、headers 和 requestBody 占位符），便于后续填入真实 API 配置。
6. THE AIService 实现 SHALL 通过 Riverpod Provider 注入，默认使用 MockAIService，便于切换。

---

### 需求 9：生存对话模拟页（SurvivalSimulationScreen）

**用户故事：** 作为学习者，我希望通过模拟真实对话场景练习生存英语，以便在出行前建立实际应用信心。

#### 验收标准

1. THE App SHALL 在底部导航栏新增"对话"Tab，点击后进入 SurvivalSimulationScreen。
2. THE SurvivalSimulationScreen SHALL 以类微信聊天气泡 UI 展示对话内容，区分"AI 角色"（左侧气泡）和"用户"（右侧气泡）。
3. THE SurvivalSimulationScreen SHALL 提供场景选择器，支持至少 3 个预设场景（如：海关入境、酒店入住、餐厅点餐）。
4. WHEN 用户选择场景，THE App SHALL 加载该场景的预设对话脚本，AI 角色发出第一句话。
5. THE SurvivalSimulationScreen SHALL 提供预设回复选项（至少 3 个），用户点击后作为用户发言加入对话。
6. WHEN 用户选择回复，THE App SHALL 根据预设脚本推进对话，AI 角色给出下一句回应。
7. WHEN 用户的回复选项中包含不属于 Ogden 850 词的单词，THE App SHALL 以高亮标注提示用户（调用 AIService.validateOgden）。
8. WHEN 对话场景完成（到达脚本终点），THE App SHALL 显示完成提示和场景总结。
9. THE SurvivalSimulationScreen 当前 SHALL 运行在 Mock 模式，所有对话内容来自预设脚本，不发起真实 API 请求。
10. THE SurvivalSimulationScreen SHALL 预留 AI 接入点注释，标明未来替换为真实 AI 响应的位置。

---

### 需求 10：数据持久化与状态管理

**用户故事：** 作为学习者，我希望所有学习数据在 App 重启后保持不变，以便持续积累学习成果。

#### 验收标准

1. THE App SHALL 将冷启动评估完成状态持久化存储在 SharedPreferences 中，键名为 `assessment_completed`。
2. THE App SHALL 将冷启动评估中"认识"的单词列表持久化，并在评估完成后批量初始化对应的 SRS 记录（masteryLevel = 1）。
3. THE App SHALL 保持现有 SRS 数据、收藏数据、学习进度数据的持久化逻辑不变。
4. WHEN App 从冷启动评估跳转至主界面，THE ProgressDotMatrix SHALL 立即反映评估结果（已评估为"认识"的单词方格变为绿色）。
5. THE App SHALL 在 Riverpod Provider 层统一管理评估状态，避免直接在 UI 层读写 SharedPreferences。

