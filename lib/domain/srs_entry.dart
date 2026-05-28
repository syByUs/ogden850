/// 间隔重复系统（SRS）单词记录
///
/// 记录每个单词的复习状态，用于 SM-2 算法调度复习计划。
class SRSEntry {
  final String word;
  final int reviewCount; // 累计复习次数
  final int masteryLevel; // 掌握等级 0–5
  final String? lastReviewDate; // 上次复习日期（ISO 8601 日期，如 "2024-01-15"）
  final String nextReviewDate; // 下次复习日期（ISO 8601 日期）

  const SRSEntry({
    required this.word,
    this.reviewCount = 0,
    this.masteryLevel = 0,
    this.lastReviewDate,
    required this.nextReviewDate,
  });

  factory SRSEntry.fromJson(Map<String, dynamic> json) => SRSEntry(
    word: json['word'] as String,
    reviewCount: json['reviewCount'] as int? ?? 0,
    masteryLevel: json['masteryLevel'] as int? ?? 0,
    lastReviewDate: json['lastReviewDate'] as String?,
    nextReviewDate: json['nextReviewDate'] as String,
  );

  Map<String, dynamic> toJson() => {
    'word': word,
    'reviewCount': reviewCount,
    'masteryLevel': masteryLevel,
    'lastReviewDate': lastReviewDate,
    'nextReviewDate': nextReviewDate,
  };

  SRSEntry copyWith({
    int? reviewCount,
    int? masteryLevel,
    String? lastReviewDate,
    String? nextReviewDate,
  }) => SRSEntry(
    word: word,
    reviewCount: reviewCount ?? this.reviewCount,
    masteryLevel: masteryLevel ?? this.masteryLevel,
    lastReviewDate: lastReviewDate ?? this.lastReviewDate,
    nextReviewDate: nextReviewDate ?? this.nextReviewDate,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SRSEntry &&
          runtimeType == other.runtimeType &&
          word == other.word &&
          reviewCount == other.reviewCount &&
          masteryLevel == other.masteryLevel &&
          lastReviewDate == other.lastReviewDate &&
          nextReviewDate == other.nextReviewDate;

  @override
  int get hashCode => Object.hash(
    word,
    reviewCount,
    masteryLevel,
    lastReviewDate,
    nextReviewDate,
  );

  @override
  String toString() =>
      'SRSEntry(word: $word, masteryLevel: $masteryLevel, nextReviewDate: $nextReviewDate)';
}
