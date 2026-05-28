# 架构设计文档

## 概述

本次重构在现有 Flutter + Riverpod 3 + SharedPreferences + flutter_tts 技术栈基础上进行增量改造，不替换底层架构，而是通过扩展数据模型、新增 Provider、新增页面和改造现有页面来实现四个模块的功能目标。

核心设计原则：
- **最小侵入**：现有 SRS、收藏、进度等功能保持不变，新功能以扩展方式叠加
- **数据驱动**：黄金18词的词块数据以静态 Dart 代码内置，无需修改 JSON 资产文件
- **Mock 优先**：AI 功能以 Mock 实现为主，通过抽象接口预留真实 API 接入点
- **性能意识**：进度点阵墙使用 RepaintBoundary + CustomPainter 绘制，避免 850 个 Widget 的重建开销

### UI 设计规范（来自 ui-design/ 目录）

项目已提供两个 HTML 原型文件，实现时须严格遵循：

**新手冷启动界面（`ui-design/新手冷启动.html`）**：
- 背景色：`#FAF6ED`（paper-cream），字体：EB Garamond（标题）+ Inter（正文）
- 顶部 AppBar：左侧关闭按钮，居中标题 "Basic English"，高度 64px，底部细线分隔
- 进度条：细线（1px），黑色填充，上方显示 "N / 20 Words"（label-caps 样式，全大写）
- 卡片堆叠：前景卡片（白色，圆角 xl，card-shadow）+ 背景卡片（缩小 scale-95，下移 translate-y-4，透明度 0.8）
- 卡片内容：仅显示英文单词，使用 display-lg-mobile 字号（40px），EB Garamond 字体
- 拖拽提示标签：左滑显示红色 "Unseen" 标签（旋转 -15°），右滑显示绿色 "Known" 标签（旋转 15°），随拖拽距离渐显
- 底部按钮行：左侧"Unseen"（圆形，白底黑边，红色 × 图标）+ 右侧"Known"（圆形，黑底白字，白色 ✓ 图标）
- 滑出动画：translateX(±500px) + rotate(±30deg) + opacity 0，时长 400ms

**评估结算界面（`ui-design/新手评估结算.html`）**：
- 全屏居中布局，背景 paper-cream
- 标题："You're off to a great start!"，EB Garamond display-lg-mobile，淡入上移动画（delay 0.2s）
- 圆环进度图：SVG，半径 46，描边宽 3，金色渐变（harvest-gold → spice-amber），带发光滤镜，顺时针填充动画（2s cubic-bezier）
- 圆环内：数字计数器（从 0 动画到目标值，ease-out-expo），下方 "Words Mastered" 标签
- 说明文案：灰色，高亮关键数字（黑色加粗），淡入动画（delay 1.2s）
- 按钮："Enter Survival Arsenal"，黑底白字，全宽，hover 变 spice-amber，右侧箭头图标（hover 右移）

---

## 架构

### 整体分层

```
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                     │
│  screens/  ←→  widgets/  ←→  Riverpod Providers         │
├─────────────────────────────────────────────────────────┤
│                   Domain Layer                           │
│  Word / WordCombination / SRSEntry / ProgressState       │
│  GoldenWordsDataService / AIService (abstract)           │
├─────────────────────────────────────────────────────────┤
│                   Data Layer                             │
│  AssetsWordDataSource / LocalStorageDataSource           │
│  WordRepositoryImpl / MockAIService / HttpAIService      │
└─────────────────────────────────────────────────────────┘
```

### 新增文件结构

```
lib/
  domain/
    word.dart                          # 扩展 Word 模型，新增 WordCombination
    golden_words_data_service.dart     # 黄金18词静态数据服务（新增）
    ai_service.dart                    # AIService 抽象类（新增）
  data/
    mock_ai_service.dart               # MockAIService 实现（新增）
    http_ai_service.dart               # HttpAIService 骨架（新增）
  providers/
    assessment_provider.dart           # 冷启动评估状态管理（新增）
    ai_provider.dart                   # AIService Provider（新增）
    survival_quiz_provider.dart        # 生存降维题库 Provider（新增）
  presentation/
    screens/
      initial_assessment_screen.dart   # 冷启动评估界面（新增）
      golden_words_screen.dart         # 黄金18词实验室（新增）
      survival_simulation_screen.dart  # 生存对话模拟页（新增）
      home_screen.dart                 # 改造：新增点阵墙 + Banner
      word_detail_screen.dart          # 改造：新增降维版块 + 词块实验室
      quiz_screen.dart                 # 改造：新增生存降维题型
    widgets/
      progress_dot_matrix.dart         # 进度点阵墙 Widget（新增）
      word_combination_tile.dart       # 词块条目 Widget（新增）
      survival_quiz_question.dart      # 生存降维题目 Widget（新增）
```

### 导航流程

```
App 启动
  │
  ├─ 首次启动（assessment_completed = false）
  │    └─→ InitialAssessmentScreen
  │              └─→ 结算页 → 写入 SharedPreferences → AppShell
  │
  └─ 非首次启动（assessment_completed = true）
       └─→ AppShell（底部5个Tab）
                ├─ Tab 0: DashboardScreen（首页，含点阵墙 + 黄金18词Banner）
                ├─ Tab 1: FavoritesScreen（收藏，不变）
                ├─ Tab 2: ProgressScreen（进度，不变）
                ├─ Tab 3: SurvivalSimulationScreen（生存对话，新增）
                └─ Tab 4: SettingsScreen（设置，不变）
```

---

## 组件与接口

### 1. Word 模型扩展

`Word` 类新增四个字段，保持向后兼容（JSON 反序列化时字段缺失使用默认值）：

```dart
class Word {
  // 现有字段...
  final bool isGolden18;
  final List<WordCombination> combinations;
  final List<String> advancedReplacements;
  final List<String> survivalPhrases;
}

class WordCombination {
  final String phrase;    // 词块，如 "put off"
  final String meaning;   // 中文释义，如 "推迟"
  final String exampleEn; // 英文例句
  final String exampleCn; // 例句中文翻译
}
```

### 2. GoldenWordsDataService

静态服务类，内置黄金18词的词块和降维替换词数据：

```dart
class GoldenWordsDataService {
  static const Set<String> goldenWords = {
    'make', 'get', 'give', 'take', 'come', 'go', 'send', 'put',
    'seem', 'let', 'keep', 'have', 'do', 'be', 'say', 'see', 'know', 'think'
  };

  // 为词汇列表注入黄金词数据
  static List<Word> enrich(List<Word> words);

  // 获取某个黄金词的词块数据
  static List<WordCombination> getCombinations(String word);

  // 获取某个黄金词的降维替换词
  static List<String> getAdvancedReplacements(String word);
}
```

### 3. AIService 抽象接口

```dart
abstract class AIService {
  /// 将复杂中英文翻译为 Ogden 850 词极简英语
  Future<String> translateToOgden(String input);

  /// 校验文本中不属于 Ogden 850 词的单词，返回违规词列表
  Future<List<String>> validateOgden(String text);
}
```

### 4. AssessmentNotifier

管理冷启动评估的完整状态：

```dart
class AssessmentState {
  final bool isCompleted;       // 是否已完成评估（来自 SharedPreferences）
  final List<Word> sampleWords; // 随机抽取的 20 个评估单词
  final Set<String> knownWords; // 用户标记为"认识"的单词集合
  final int currentIndex;       // 当前卡片索引
  final bool isSettling;        // 是否正在结算动画中
}
```

### 5. SurvivalQuizQuestion 数据模型

```dart
class SurvivalQuizQuestion {
  final String scenarioCn;    // 中文场景描述（题干）
  final List<String> options; // 4 个 Ogden 词组选项
  final int correctIndex;     // 正确答案索引
  final String explanation;   // 正确答案的场景解析（答错后显示）
}
```

### 6. SurvivalScenario 对话模型

```dart
class SurvivalScenario {
  final String id;
  final String title;         // 场景名称，如 "海关入境"
  final String description;   // 场景简介
  final List<DialogTurn> script; // 预设对话脚本
}

class DialogTurn {
  final bool isAI;            // true = AI 角色，false = 用户选择
  final String content;       // AI 台词 或 用户选项文本
  final List<String>? userOptions; // 若为用户回合，提供选项列表
  final int? nextTurnIndex;   // 选择后跳转的下一个 turn 索引（null = 结束）
}
```

---

## 数据模型

### Word 完整模型（扩展后）

| 字段 | 类型 | 说明 | 默认值 |
|------|------|------|--------|
| `w` | `String` | 英文单词 | 必填 |
| `c` | `String` | 分类（op/gt/pt/qg/qo） | 必填 |
| `zh` | `String` | 中文释义 | 必填 |
| `en` | `String` | 英文释义 | 必填 |
| `ex` | `String` | 英文例句 | 必填 |
| `exz` | `String` | 例句中文翻译 | 必填 |
| `s` | `List<String>` | 同义词列表 | `[]` |
| `ipa` | `String` | IPA 音标 | `''` |
| `isGolden18` | `bool` | 是否黄金18词 | `false` |
| `combinations` | `List<WordCombination>` | 词块搭配列表 | `[]` |
| `advancedReplacements` | `List<String>` | 可替代高级词 | `[]` |
| `survivalPhrases` | `List<String>` | 生存场景句式 | `[]` |

### WordCombination 模型

| 字段 | 类型 | 说明 |
|------|------|------|
| `phrase` | `String` | 词块短语，如 "get back" |
| `meaning` | `String` | 中文释义，如 "取回；回来" |
| `exampleEn` | `String` | 英文例句 |
| `exampleCn` | `String` | 例句中文翻译 |

### AssessmentState 模型

| 字段 | 类型 | 说明 |
|------|------|------|
| `isCompleted` | `bool` | 是否已完成评估 |
| `sampleWords` | `List<Word>` | 随机抽取的 20 词 |
| `knownWords` | `Set<String>` | 用户标记认识的词 |
| `currentIndex` | `int` | 当前卡片索引（0–19） |
| `isSettling` | `bool` | 是否在结算阶段 |

### SurvivalQuizQuestion 模型

| 字段 | 类型 | 说明 |
|------|------|------|
| `scenarioCn` | `String` | 中文场景题干 |
| `options` | `List<String>` | 4 个选项 |
| `correctIndex` | `int` | 正确答案索引 |
| `explanation` | `String` | 答案解析 |

---

## 正确性属性

*属性（Property）是在所有合法输入下都应成立的系统行为特征——它是人类可读规范与机器可验证正确性保证之间的桥梁。*


### 正确性属性列表

基于对所有验收标准的可测试性分析，以下属性应通过属性测试（Property-Based Testing）框架（项目已引入 `glados` 包）进行验证。

---

Property 1: Word 序列化往返一致性
*对任意* 合法的 Word 对象（包含所有新增字段），将其序列化为 JSON 再反序列化，应得到与原始对象相等的 Word 对象。
**Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 1.7**

---

Property 2: Word 相等性包含新增字段
*对任意* 两个仅在 `isGolden18`、`combinations`、`advancedReplacements` 或 `survivalPhrases` 字段上存在差异的 Word 对象，`==` 运算符应返回 `false`，且两者的 `hashCode` 应不同。
**Validates: Requirements 1.8**

---

Property 3: enrich 方法的黄金词标记与非黄金词不变性
*对任意* 词汇列表，调用 `GoldenWordsDataService.enrich(words)` 后：
- 所有单词名称在 goldenWords 集合中的词，其 `isGolden18` 应为 `true`，`combinations` 和 `advancedReplacements` 应非空
- 所有单词名称不在 goldenWords 集合中的词，其 `isGolden18` 应为 `false`，且其他原有字段（w, c, zh, en, ex, exz, s, ipa）应与原始值完全相同
**Validates: Requirements 2.3, 2.4**

---

Property 4: 黄金词数据完整性不变量
*对任意* 黄金18词中的单词，`GoldenWordsDataService.getCombinations(word)` 返回的列表长度应 ≥ 3，`GoldenWordsDataService.getAdvancedReplacements(word)` 返回的列表长度应 ≥ 3。
**Validates: Requirements 2.1, 2.2**

---

Property 5: 评估结果批量 SRS 初始化
*对任意* 非空的"认识"单词集合，调用批量 SRS 初始化后，集合中每个单词的 SRS 记录的 `masteryLevel` 应等于 1。
**Validates: Requirements 3.8, 10.2**

---

Property 6: 掌握基数计算正确性
*对任意* 右滑数量 n（0 ≤ n ≤ 20），掌握基数应等于 `min(n × 15, 850)`。
**Validates: Requirements 3.6**

---

Property 7: QuizEngine 多题型生成一致性
*对任意* 题型配置（enToZh / zhToEn / survival），QuizEngine 生成的题目列表中每道题的类型应与配置一致，且题目数量不超过可用题库大小。
**Validates: Requirements 7.4, 7.8**

---

Property 8: MockAIService validateOgden 正确性
*对任意* 仅由 Ogden 850 词词表中单词组成的英文文本，`MockAIService.validateOgden(text)` 应返回空列表；*对任意* 包含至少一个非 Ogden 词的文本，应返回非空列表。
**Validates: Requirements 8.4**

---

Property 9: 点阵墙掌握数量统计一致性
*对任意* SRS 数据集合，`ProgressDotMatrix` 显示的"已掌握"数量应等于 SRS 数据中 `masteryLevel ≥ 1` 的单词数量。
**Validates: Requirements 4.7**

---

Property 10: 评估抽样完整性
*对任意* 850 词词汇列表，`AssessmentNotifier` 抽取的评估样本大小应恰好为 20，且所有抽取的单词均来自原始词汇列表（无重复，无越界）。
**Validates: Requirements 3.3**

---

## 错误处理

### 数据加载错误
- `AssetsWordDataSource` 加载失败时，`allWordsProvider` 进入 `AsyncError` 状态
- `InitialAssessmentScreen` 监听 `allWordsProvider`，在 `AsyncError` 时显示错误提示和"跳过评估"按钮
- 跳过评估时直接写入 `assessment_completed = true` 并进入主界面

### TTS 错误
- 词块实验室中每个词块的 TTS 按钮独立调用 `ttsNotifierProvider`
- TTS 不可用时隐藏播放按钮（与现有逻辑一致）

### AI 服务错误
- `MockAIService` 不会抛出异常，始终返回预设响应
- `HttpAIService` 在网络错误时返回 `Future.error`，调用方需处理
- `SurvivalSimulationScreen` 当前使用 Mock 模式，不涉及真实网络错误

### 评估状态异常
- 若 SharedPreferences 读取失败，`assessmentProvider` 默认返回 `isCompleted = false`（保守策略，重新评估）

---

## 测试策略

### 双轨测试方法

本项目采用单元测试 + 属性测试的双轨策略：
- **单元测试**：验证具体示例、边界条件和错误场景
- **属性测试**：验证普遍性质，使用 `glados` 包（项目已引入）进行随机输入覆盖

### 属性测试配置

- 每个属性测试最少运行 100 次迭代
- 使用 `Glados` 生成随机 `Word` 对象、随机字符串列表等测试数据
- 每个属性测试注释标注对应的设计属性编号

标注格式：`// Feature: ogden-survival-rebuild, Property N: <属性描述>`

### 单元测试重点

- `Word.fromJson` / `Word.toJson` 往返测试（含新字段）
- `GoldenWordsDataService.enrich` 的黄金词标记和非黄金词不变性
- `AssessmentNotifier` 的掌握基数计算逻辑
- `QuizEngine` 多题型生成逻辑
- `MockAIService.validateOgden` 的词表校验逻辑

### 集成测试重点

- 冷启动评估完整流程（首次启动 → 滑动评估 → 结算 → 进入主界面）
- 进度点阵墙与 SRS 数据的同步
- 词块实验室 TTS 播放功能

### 不测试的内容

- UI 视觉设计（颜色、字号、动画效果）
- 架构分层约束（RepaintBoundary 使用、Provider 注入方式）
- 性能指标（加载时间、帧率）
