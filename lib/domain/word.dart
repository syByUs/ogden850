/// 单词数据模型
///
/// 对应 Ogden's Basic English 850 词数据集中的一个词条。
class Word {
  final String w; // 单词
  final String c; // 分类: op/gt/pt/qg/qo
  final String zh; // 中文释义
  final String en; // 英文释义
  final String ex; // 英文例句
  final String exz; // 例句中文翻译
  final List<String> s; // 同义词列表
  final String ipa; // IPA 音标（如 /kʌm/）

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
    'w': w,
    'c': c,
    'zh': zh,
    'en': en,
    'ex': ex,
    'exz': exz,
    's': s,
    'ipa': ipa,
  };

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
          ipa == other.ipa;

  @override
  int get hashCode =>
      Object.hash(w, c, zh, en, ex, exz, Object.hashAll(s), ipa);

  @override
  String toString() => 'Word(w: $w, c: $c, zh: $zh, ipa: $ipa)';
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
