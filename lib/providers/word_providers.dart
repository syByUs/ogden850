import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/word_repository_impl.dart';
import '../domain/golden_words_data_service.dart';
import '../domain/word.dart';
import '../domain/word_repository.dart';

/// WordRepository 全局 Provider
///
/// 提供 [WordRepository] 的单例实例，供所有 Provider 共享。
final wordRepositoryProvider = Provider<WordRepository>((ref) {
  return WordRepositoryImpl();
});

/// 全量词汇列表 Provider
///
/// 从 [WordRepository] 异步加载全部 850 个词汇，
/// 并通过 [GoldenWordsDataService.enrich] 注入黄金18词的词块数据。
final allWordsProvider = FutureProvider<List<Word>>((ref) async {
  final repository = ref.watch(wordRepositoryProvider);
  final words = await repository.getAllWords();
  return GoldenWordsDataService.enrich(words);
});

/// 按筛选条件过滤的词汇列表 Provider
///
/// 根据 [WordFilter] 中的分类和搜索关键词过滤词汇列表。
/// 若 filter 为 null 或两个条件均为空，则返回全量词汇。
final filteredWordsProvider = FutureProvider.family<List<Word>, WordFilter?>((
  ref,
  filter,
) async {
  final repository = ref.watch(wordRepositoryProvider);
  if (filter == null) {
    return repository.getAllWords();
  }
  if (filter.category != null && filter.searchQuery != null) {
    // 同时有分类和搜索条件：先按分类过滤，再按搜索过滤
    final byCategory = await repository.getWordsByCategory(filter.category!);
    final lowerQuery = filter.searchQuery!.toLowerCase();
    return byCategory
        .where(
          (word) =>
              word.w.toLowerCase().contains(lowerQuery) ||
              word.zh.contains(filter.searchQuery!),
        )
        .toList();
  }
  if (filter.category != null) {
    return repository.getWordsByCategory(filter.category!);
  }
  if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
    return repository.searchWords(filter.searchQuery!);
  }
  return repository.getAllWords();
});
