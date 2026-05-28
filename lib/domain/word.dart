/// 词块搭配模型
///
/// 由黄金18词构成的高频短语搭配，包含短语、中文释义、英文例句和例句中文翻译。
class WordCombination {
  final String phrase; // 词块，如 "put off"
  final String meaning; // 中文释义，如 "推迟"
  final String exampleEn; // 英文例句
  final String exampleCn; // 例句中文翻译

  const WordCombination({
    required this.phrase,
    required this.meaning,
    required this.exampleEn,
    required this.exampleCn,
  });

  factory WordCombination.fromJson(Map<String, dynamic> json) =>
      WordCombination(
        phrase: json['phrase'] as String,
        meaning: json['meaning'] as String,
        exampleEn: json['exampleEn'] as String,
        exampleCn: json['exampleCn'] as String,
      );

  Map<String, dynamic> toJson() => {
    'phrase': phrase,
    'meaning': meaning,
    'exampleEn': exampleEn,
    'exampleCn': exampleCn,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordCombination &&
          runtimeType == other.runtimeType &&
          phrase == other.phrase &&
          meaning == other.meaning &&
          exampleEn == other.exampleEn &&
          exampleCn == other.exampleCn;

  @override
  int get hashCode => Object.hash(phrase, meaning, exampleEn, exampleCn);

  @override
  String toString() => 'WordCombination(phrase: $phrase, meaning: $meaning)';
}

/// 单词数据模型
///
/// 对应 Ogden's Basic English 850 词数据集中的一个词条。
/// 新增字段（isGolden18, combinations, advancedReplacements, survivalPhrases）
/// 向后兼容：JSON 反序列化时字段缺失使用默认值，不抛出异常。
class Word {
  final String w; // 单词
  final String c; // 分类: op/gt/pt/qg/qo
  final String zh; // 中文释义
  final String en; // 英文释义
  final String ex; // 英文例句
  final String exz; // 例句中文翻译
  final List<String> s; // 同义词列表
  final String ipa; // IPA 音标（如 /kʌm/）

  // === 重塑新增字段 ===
  final bool isGolden18; // 是否属于黄金18核心动词
  final List<WordCombination> combinations; // 词块/短语搭配列表
  final List<String> advancedReplacements; // 该词可替代的高级词汇（降维映射）
  final List<String> survivalPhrases; // 生存场景极简句式

  const Word({
    required this.w,
    required this.c,
    required this.zh,
    required this.en,
    required this.ex,
    required this.exz,
    required this.s,
    this.ipa = '',
    this.isGolden18 = false,
    this.combinations = const [],
    this.advancedReplacements = const [],
    this.survivalPhrases = const [],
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
    isGolden18: json['isGolden18'] as bool? ?? false,
    combinations:
        (json['combinations'] as List<dynamic>?)
            ?.map((e) => WordCombination.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    advancedReplacements: List<String>.from(json['advancedReplacements'] ?? []),
    survivalPhrases: List<String>.from(json['survivalPhrases'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'w': w,
    'c': c,
    'zh': zh,
    'en': en,
    'ex': ex,
    'exz': exz,
    's': s,
    'ipa': ipa,
    'isGolden18': isGolden18,
    'combinations': combinations.map((e) => e.toJson()).toList(),
    'advancedReplacements': advancedReplacements,
    'survivalPhrases': survivalPhrases,
  };

  Word copyWith({
    String? w,
    String? c,
    String? zh,
    String? en,
    String? ex,
    String? exz,
    List<String>? s,
    String? ipa,
    bool? isGolden18,
    List<WordCombination>? combinations,
    List<String>? advancedReplacements,
    List<String>? survivalPhrases,
  }) => Word(
    w: w ?? this.w,
    c: c ?? this.c,
    zh: zh ?? this.zh,
    en: en ?? this.en,
    ex: ex ?? this.ex,
    exz: exz ?? this.exz,
    s: s ?? this.s,
    ipa: ipa ?? this.ipa,
    isGolden18: isGolden18 ?? this.isGolden18,
    combinations: combinations ?? this.combinations,
    advancedReplacements: advancedReplacements ?? this.advancedReplacements,
    survivalPhrases: survivalPhrases ?? this.survivalPhrases,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Word &&
          runtimeType == other.runtimeType &&
          w == other.w &&
          c == other.c &&
          zh == other.zh &&
          en == other.en &&
          ex == other.ex &&
          exz == other.exz &&
          _listEquals(s, other.s) &&
          ipa == other.ipa &&
          isGolden18 == other.isGolden18 &&
          _listEquals(combinations, other.combinations) &&
          _listEquals(advancedReplacements, other.advancedReplacements) &&
          _listEquals(survivalPhrases, other.survivalPhrases);

  @override
  int get hashCode => Object.hash(
    w,
    c,
    zh,
    en,
    ex,
    exz,
    Object.hashAll(s),
    ipa,
    isGolden18,
    Object.hashAll(combinations),
    Object.hashAll(advancedReplacements),
    Object.hashAll(survivalPhrases),
  );

  @override
  String toString() =>
      'Word(w: $w, c: $c, zh: $zh, ipa: $ipa, isGolden18: $isGolden18)';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// 词汇筛选条件
class WordFilter {
  final String? category;
  final String? searchQuery;

  const WordFilter({this.category, this.searchQuery});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordFilter &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          searchQuery == other.searchQuery;

  @override
  int get hashCode => Object.hash(category, searchQuery);

  @override
  String toString() =>
      'WordFilter(category: $category, searchQuery: $searchQuery)';
}
