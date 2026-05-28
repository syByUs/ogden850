import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/srs_engine.dart';
import '../domain/srs_entry.dart';
import '../domain/word.dart';
import 'word_providers.dart';

/// SRS 状态管理 Notifier
///
/// 管理所有单词的 SRS（间隔重复）数据，提供认识/不认识操作和到期词汇查询。
/// 状态为 `Map<String, SRSEntry>`，键为单词字符串。
class SRSNotifier extends AsyncNotifier<Map<String, SRSEntry>> {
  @override
  Future<Map<String, SRSEntry>> build() async {
    final repository = ref.read(wordRepositoryProvider);
    return repository.getSRSData();
  }

  /// 记录"认识"操作
  ///
  /// 提升 [word] 的掌握等级，更新下次复习日期，并持久化保存。
  Future<void> recordKnown(String word) async {
    final currentData = state.valueOrNull ?? {};
    final entry =
        currentData[word] ??
        SRSEntry(word: word, nextReviewDate: SRSEngine.today());
    final updatedEntry = SRSEngine.applyKnown(entry);
    final newData = Map<String, SRSEntry>.from(currentData)
      ..[word] = updatedEntry;
    state = AsyncData(newData);
    final repository = ref.read(wordRepositoryProvider);
    await repository.saveSRSData(newData);
  }

  /// 记录"不认识"操作
  ///
  /// 将 [word] 的掌握等级重置为 0，下次复习日期设为今日，并持久化保存。
  Future<void> recordUnknown(String word) async {
    final currentData = state.valueOrNull ?? {};
    final entry =
        currentData[word] ??
        SRSEntry(word: word, nextReviewDate: SRSEngine.today());
    final updatedEntry = SRSEngine.applyUnknown(entry);
    final newData = Map<String, SRSEntry>.from(currentData)
      ..[word] = updatedEntry;
    state = AsyncData(newData);
    final repository = ref.read(wordRepositoryProvider);
    await repository.saveSRSData(newData);
  }

  /// 获取到期词汇列表
  ///
  /// 从 [allWords] 中筛选出需要复习的单词：
  /// - 在 SRS 数据中且 nextReviewDate <= 今日的单词
  /// - 未出现在 SRS 数据中的单词（从未复习过，视为到期）
  List<Word> getDueWords(List<Word> allWords) {
    final srsData = state.valueOrNull ?? {};
    return allWords.where((word) {
      final entry = srsData[word.w];
      if (entry == null) return true; // 从未复习过，视为到期
      return SRSEngine.isDue(entry);
    }).toList();
  }

  /// 获取到期词汇数量
  ///
  /// 等同于 [getDueWords] 的长度，但更高效（避免创建列表）。
  int getDueCount(List<Word> allWords) {
    final srsData = state.valueOrNull ?? {};
    return allWords.where((word) {
      final entry = srsData[word.w];
      if (entry == null) return true;
      return SRSEngine.isDue(entry);
    }).length;
  }
}

/// SRS Notifier 全局 Provider
final srsNotifierProvider =
    AsyncNotifierProvider<SRSNotifier, Map<String, SRSEntry>>(SRSNotifier.new);
