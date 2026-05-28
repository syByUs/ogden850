# 设计文档

## 概述

本应用是一款基于 Ogden's Basic English 850 词数据集的 Flutter 移动端英语学习 App。应用采用离线优先架构，将全量词汇数据打包在 assets 中，通过 SharedPreferences 保存用户的收藏和学习进度。UI 层使用 Flutter Widget 树构建，状态管理采用 **Riverpod 3**（`flutter_riverpod: ^2.x` + `riverpod_annotation`），路由使用 **GoRouter**。

UI 风格采用 Material 3，主色调为靛蓝（Indigo），搭配柔和的卡片阴影和圆角设计，营造简洁、专注的学习氛围。支持系统级深色/浅色模式自动切换。

---

## 架构

应用采用分层架构，分为三层：

```
┌─────────────────────────────────────────────┐
│              Presentation Layer              │
│   (Flutter Screens / Widgets / Providers)    │
├─────────────────────────────────────────────┤
│               Domain Layer                   │
│   (Use Cases / Repositories Interface)       │
├─────────────────────────────────────────────┤
│            Data / Infrastructure Layer       │
│  (Assets JSON Loader / Local Storage)        │
└─────────────────────────────────────────────┘
```

```mermaid
graph TD
    A[App Entry - main.dart] --> B[GoRouter]
    B --> C[HomeScreen]
    B --> D[WordDetailScreen]
    B --> E[FlashcardScreen]
    B --> F[QuizScreen]
    B --> G[FavoritesScreen]
    B --> H[ProgressScreen]

    C --> I[WordListProvider]
    D --> J[WordDetailProvider]
    E --> K[FlashcardProvider]
    F --> L[QuizProvider]
    G --> M[FavoritesProvider]
    H --> N[ProgressProvider]

    I --> O[WordRepository]
    J --> O
    K --> O
    L --> O
    M --> O
    N --> O

    O --> P[AssetsWordDataSource]
    O --> Q[LocalStorageDataSource]

    P --> R[assets/data/words.json]
    Q --> S[SharedPreferences / Hive]
```

---

## 组件与接口

### 路由（GoRouter）

| 路由路径 | 页面 | 说明 |
|---|---|---|
| `/` | HomeScreen | 首页，词汇列表 + 分类筛选 + 搜索 |
| `/word/:id` | WordDetailScreen | 单词详情页 |
| `/flashcard` | FlashcardScreen | 抽认卡学习 |
| `/quiz` | QuizScreen | 测验页 |
| `/favorites` | FavoritesScreen | 收藏列表 |
| `/progress` | ProgressScreen | 学习进度 |

### Providers（Riverpod）

```dart
// 词汇数据 Provider（Riverpod 3 注解风格）
@riverpod
WordRepository wordRepository(WordRepositoryRef ref);

@riverpod
Future<List<Word>> allWords(AllWordsRef ref);

@riverpod
List<Word> filteredWords(FilteredWordsRef ref, WordFilter filter);

// 收藏 Provider
@riverpod
class FavoritesNotifier extends _$FavoritesNotifier {
  @override
  Future<Set<String>> build();
  Future<void> toggle(String word);
}

// 学习进度 Provider
@riverpod
class ProgressNotifier extends _$ProgressNotifier {
  @override
  Future<ProgressState> build();
  Future<void> markStudied(List<String> words);
  void updateStreak();
}

// Flashcard Provider
@riverpod
class FlashcardNotifier extends _$FlashcardNotifier {
  @override
  FlashcardState build(FlashcardConfig config);
  void flip();
  void markKnown();
  void markUnknown();
}

// Quiz Provider
@riverpod
class QuizNotifier extends _$QuizNotifier {
  @override
  QuizState build(QuizConfig config);
  void answer(int optionIndex);
  void next();
}
```

### 核心 Widget

- `WordListTile` — 词汇列表中的单条词汇卡片
- `CategoryFilterChip` — 分类筛选标签
- `FlashcardWidget` — 可翻转的抽认卡（使用 AnimationController 实现 3D 翻转）
- `QuizOptionButton` — 测验选项按钮（支持正确/错误高亮状态）
- `ProgressRing` — 圆形进度环，显示学习百分比
- `StreakBadge` — 连续学习天数徽章

---

## 数据模型

### Word（单词）

```dart
class Word {
  final String w;       // 单词
  final String c;       // 分类: op/gt/pt/qg/qo
  final String zh;      // 中文释义
  final String en;      // 英文释义
  final String ex;      // 英文例句
  final String exz;     // 例句中文翻译
  final List<String> s; // 同义词列表
  final String ipa;     // IPA 音标（如 /kʌm/）

  const Word({
    required this.w,
    required this.c,
    required this.zh,
    required this.en,
    required this.ex,
    required this.exz,
    required this.s,
    this.ipa = '',
  });

  factory Word.fromJson(Map<String, dynamic> json) => Word(
    w: json['w'] as String,
    c: json['c'] as String,
    zh: json['zh'] as String,
    en: json['en'] as String,
    ex: json['ex'] as String,
    exz: json['exz'] as String,
    s: List<String>.from(json['s'] ?? []),
    ipa: json['ipa'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'w': w, 'c': c, 'zh': zh, 'en': en,
    'ex': ex, 'exz': exz, 's': s, 'ipa': ipa,
  };
}
```

### WordFilter（筛选条件）

```dart
class WordFilter {
  final String? category;   // null 表示全部分类
  final String? searchQuery; // null 或空字符串表示不过滤

  const WordFilter({this.category, this.searchQuery});
}
```

### FlashcardState

```dart
class FlashcardState {
  final List<Word> deck;        // 待学习卡片队列
  final List<Word> known;       // 本轮已认识
  final List<Word> unknown;     // 本轮不认识（待复习）
  final int currentIndex;       // 当前卡片索引
  final bool isFlipped;         // 是否已翻转
  final bool isComplete;        // 本轮是否结束
}
```

### QuizState

```dart
class QuizState {
  final List<QuizQuestion> questions; // 题目列表
  final int currentIndex;             // 当前题目索引
  final List<int?> answers;           // 用户答案（null 表示未答）
  final bool isComplete;              // 是否结束
}

class QuizQuestion {
  final Word word;                // 题目单词
  final List<String> options;    // 4 个中文选项
  final int correctIndex;        // 正确答案索引
}
```

### ProgressState

```dart
class ProgressState {
  final Set<String> studiedWords;   // 已学习单词集合（单词字符串）
  final int streakDays;             // 连续学习天数
  final String? lastStudyDate;      // 最后学习日期（ISO 8601 日期字符串）
}
```

### Repository 接口

```dart
abstract class WordRepository {
  Future<List<Word>> getAllWords();
  Future<List<Word>> getWordsByCategory(String category);
  Future<List<Word>> searchWords(String query);
  Future<Set<String>> getFavorites();
  Future<void> saveFavorites(Set<String> favorites);
  Future<ProgressState> getProgress();
  Future<void> saveProgress(ProgressState progress);
}
```

---

## 正确性属性

*属性（Property）是在系统所有合法执行中都应成立的特征或行为——本质上是对系统应做什么的形式化陈述。属性是人类可读规范与机器可验证正确性保证之间的桥梁。*

### 基于属性的测试概述

属性测试（Property-Based Testing, PBT）通过在大量随机生成的输入上验证通用属性来确保软件正确性。每个属性都是一个形式化规范，应对所有合法输入成立。

---

### 属性 1：Word JSON 序列化往返一致性

*对于任意* 合法的 `Word` 对象，将其序列化为 JSON 后再反序列化，应得到与原对象字段完全相同的对象。

**Validates: Requirements 7.1, 7.2**

---

### 属性 2：分类筛选结果一致性

*对于任意* 分类标识符（op / gt / pt / qg / qo），对全量词汇列表按该分类筛选后，结果中每个单词的 `c` 字段都应等于该分类标识符。

**Validates: Requirements 1.2**

---

### 属性 3：搜索过滤结果包含性

*对于任意* 非空搜索字符串 `q` 和全量词汇列表，过滤结果中的每个单词，其 `w`（英文单词）或 `zh`（中文释义）字段都应包含 `q`（大小写不敏感）。

**Validates: Requirements 1.3**

---

### 属性 4：收藏操作往返一致性

*对于任意* 单词集合，将其保存到本地存储后再读取，应得到与原集合完全相同的收藏集合。

**Validates: Requirements 5.5**

---

### 属性 5：Flashcard 牌组完整性

*对于任意* 一轮 Flashcard 学习，当所有卡片均被处理完毕时，已认识数量 + 不认识数量应等于初始牌组总数。

**Validates: Requirements 3.6**

---

### 属性 6：测验选项唯一性

*对于任意* 生成的测验题目，4 个选项中不应存在重复的中文释义，且正确答案必须包含在选项列表中。

**Validates: Requirements 4.1**

---

### 属性 7：学习进度单调递增性

*对于任意* 学习会话，完成一次 Flashcard 或测验后，已学习单词集合的大小应大于或等于会话开始前的大小（进度只增不减）。

**Validates: Requirements 6.1**

---

### 属性 8：Streak 重置正确性

*对于任意* 进度状态，若最后学习日期与当前日期相差超过 1 天，则 Streak 应被重置为 0。

**Validates: Requirements 6.5**

---

## 错误处理

| 场景 | 处理方式 |
|---|---|
| assets JSON 加载失败 | 显示错误页面，提供"重试"按钮；记录错误日志 |
| JSON 解析异常（字段缺失/类型错误） | 跳过该条词条，记录警告日志；不影响其他词条加载 |
| 本地存储读写失败 | 使用内存中的默认值继续运行；在下次操作时重试写入 |
| 词汇数量不足以生成 4 个不重复选项 | 降级为 2~3 个选项，或跳过该题目 |

---

## 测试策略

### 双轨测试方法

本项目同时采用单元测试和属性测试，两者互补：

- **单元测试**：验证具体示例、边界条件和错误场景
- **属性测试**：通过随机输入验证通用属性，覆盖大量输入组合

### 属性测试配置

- 使用 Dart 的 [`glados`](https://pub.dev/packages/glados) 库实现属性测试
- 每个属性测试至少运行 **100 次迭代**
- 每个属性测试用注释标注对应的设计属性编号
- 标注格式：`// Feature: ogden-basic-english-app, Property N: <属性描述>`

### 单元测试重点

- `Word.fromJson` / `Word.toJson` 的具体示例（含边界值：空同义词列表、特殊字符）
- `WordFilter` 筛选逻辑的边界条件（空字符串、大小写混合）
- `QuizNotifier` 生成题目时的干扰项选取逻辑
- `ProgressNotifier` 的 Streak 计算逻辑（跨日期边界）
- `FlashcardNotifier` 的状态转换（认识 → 下一张、不认识 → 放回队列）

### 属性测试重点

每个设计属性（属性 1~8）对应一个属性测试用例，使用随机生成器覆盖：

- 随机 `Word` 对象（各字段随机字符串，同义词列表随机长度）
- 随机分类标识符
- 随机搜索字符串（含空字符串、Unicode 字符）
- 随机收藏集合
- 随机 Flashcard 牌组
- 随机日期偏移量（用于 Streak 测试）
