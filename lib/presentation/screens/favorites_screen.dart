import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/srs_provider.dart';
import '../../providers/word_providers.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';
import 'word_detail_screen.dart';

/// 收藏页面
///
/// 显示用户收藏的单词列表，每条显示单词、中文释义和 SRS 掌握等级徽章。
/// 支持滑动删除取消收藏，点击跳转单词详情页。
/// 顶部提供「Flashcard 复习」和「Quiz 测验」快捷入口。
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesNotifierProvider);
    final allWordsAsync = ref.watch(allWordsProvider);
    final srsAsync = ref.watch(srsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('我的收藏')),
      body: favoritesAsync.when(
        data: (favorites) {
          if (favorites.isEmpty) {
            return _buildEmptyView(context);
          }

          // 从全量词汇中找到收藏的 Word 对象
          final allWords = allWordsAsync.valueOrNull ?? [];
          final favoriteWords = allWords
              .where((w) => favorites.contains(w.w))
              .toList();

          // 若 allWords 尚未加载，显示加载中
          if (allWordsAsync.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final srsData = srsAsync.valueOrNull ?? {};

          return Column(
            children: [
              // 顶部操作按钮
              _buildActionButtons(context, ref, favoriteWords),
              const Divider(height: 1),
              // 收藏列表
              Expanded(
                child: ListView.separated(
                  itemCount: favoriteWords.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    final word = favoriteWords[index];
                    final srsEntry = srsData[word.w];
                    final masteryLevel = srsEntry?.masteryLevel ?? 0;

                    return Dismissible(
                      key: ValueKey(word.w),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red,
                        child: const Icon(
                          Icons.favorite_border,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (_) {
                        ref
                            .read(favoritesNotifierProvider.notifier)
                            .toggle(word.w);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('已取消收藏「${word.w}」'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Row(
                          children: [
                            Text(
                              word.w,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            _SRSLevelBadge(level: masteryLevel),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            word.zh,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            _navigateToDetail(context, word, favoriteWords),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载收藏失败：$e')),
      ),
    );
  }

  /// 空列表引导提示
  Widget _buildEmptyView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_outline,
              size: 72,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 20),
            Text(
              '还没有收藏的单词',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '点击单词详情页的 ♡ 按钮收藏单词',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// 顶部「Flashcard 复习」和「Quiz 测验」按钮
  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    List<Word> favoriteWords,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: favoriteWords.isEmpty
                  ? null
                  : () => _startFlashcard(context, favoriteWords),
              icon: const Icon(Icons.style_outlined),
              label: const Text('Flashcard 复习'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: favoriteWords.isEmpty
                  ? null
                  : () => _startQuiz(context, favoriteWords),
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Quiz 测验'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 跳转到 Flashcard 复习（仅收藏词汇）
  void _startFlashcard(BuildContext context, List<Word> words) {
    final config = FlashcardConfig(words: words);
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FlashcardScreen(config: config)));
  }

  /// 跳转到 Quiz 测验（仅收藏词汇）
  void _startQuiz(BuildContext context, List<Word> words) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => QuizScreen(words: words)));
  }

  /// 跳转到单词详情页
  void _navigateToDetail(BuildContext context, Word word, List<Word> wordList) {
    final index = wordList.indexOf(word);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WordDetailScreen(
          word: word,
          wordList: wordList,
          initialIndex: index < 0 ? 0 : index,
        ),
      ),
    );
  }
}

/// SRS 掌握等级徽章
///
/// 显示 0–5 级，颜色从红（0）到绿（5）渐变。
class _SRSLevelBadge extends StatelessWidget {
  final int level;

  const _SRSLevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    final color = _levelColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        'Lv.$level',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  /// 根据等级返回颜色（0=红，5=绿）
  Color _levelColor(int level) {
    switch (level) {
      case 0:
        return AppColors.error;
      case 1:
        return const Color(0xFFE64A19); // 深橙
      case 2:
        return AppColors.spiceAmber;
      case 3:
        return AppColors.harvestGold;
      case 4:
        return const Color(0xFF558B2F); // 浅绿
      case 5:
        return AppColors.forestGreen;
      default:
        return AppColors.error;
    }
  }
}
