/// 学习进度状态数据模型
///
/// 记录用户的学习进度，包括已学习单词集合、连续学习天数和最后学习日期。
class ProgressState {
  final Set<String> studiedWords; // 已学习单词集合（曾在 Flashcard 或测验中出现过）
  final int streakDays; // 连续学习天数
  final String? lastStudyDate; // 最后学习日期（ISO 8601 日期，如 "2024-01-15"）

  const ProgressState({
    required this.studiedWords,
    this.streakDays = 0,
    this.lastStudyDate,
  });

  /// 默认初始状态
  factory ProgressState.initial() =>
      const ProgressState(studiedWords: {}, streakDays: 0, lastStudyDate: null);

  factory ProgressState.fromJson(Map<String, dynamic> json) => ProgressState(
    studiedWords: Set<String>.from(
      (json['studiedWords'] as List<dynamic>? ?? []).cast<String>(),
    ),
    streakDays: json['streakDays'] as int? ?? 0,
    lastStudyDate: json['lastStudyDate'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'studiedWords': studiedWords.toList(),
    'streakDays': streakDays,
    'lastStudyDate': lastStudyDate,
  };

  ProgressState copyWith({
    Set<String>? studiedWords,
    int? streakDays,
    String? lastStudyDate,
  }) => ProgressState(
    studiedWords: studiedWords ?? this.studiedWords,
    streakDays: streakDays ?? this.streakDays,
    lastStudyDate: lastStudyDate ?? this.lastStudyDate,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressState &&
          runtimeType == other.runtimeType &&
          _setEquals(studiedWords, other.studiedWords) &&
          streakDays == other.streakDays &&
          lastStudyDate == other.lastStudyDate;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(studiedWords.toList()..sort()),
    streakDays,
    lastStudyDate,
  );

  @override
  String toString() =>
      'ProgressState(studiedWords: ${studiedWords.length} words, streakDays: $streakDays, lastStudyDate: $lastStudyDate)';
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  if (a.length != b.length) return false;
  return a.containsAll(b);
}
