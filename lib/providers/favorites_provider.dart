import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'word_providers.dart';

/// 收藏功能 Notifier
///
/// 管理用户收藏的单词集合，支持添加/移除收藏并持久化到本地存储。
class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final repository = ref.watch(wordRepositoryProvider);
    return repository.getFavorites();
  }

  /// 切换单词的收藏状态
  ///
  /// 若 [word] 已在收藏中则移除，否则添加。操作后自动持久化。
  Future<void> toggle(String word) async {
    final current = state.valueOrNull ?? {};
    final updated = Set<String>.from(current);

    if (updated.contains(word)) {
      updated.remove(word);
    } else {
      updated.add(word);
    }

    state = AsyncValue.data(updated);

    final repository = ref.read(wordRepositoryProvider);
    await repository.saveFavorites(updated);
  }

  /// 判断单词是否已收藏（同步，从当前状态读取）
  bool isFavorite(String word) {
    return state.valueOrNull?.contains(word) ?? false;
  }
}

/// 收藏 Provider
final favoritesNotifierProvider =
    AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
      FavoritesNotifier.new,
    );
