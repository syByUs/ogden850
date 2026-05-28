import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/golden_words_data_service.dart';
import '../../domain/word.dart';
import '../../providers/word_providers.dart';
import 'word_detail_screen.dart';

/// 黄金18词核心实验室
///
/// 展示全部 18 个黄金动词，每条显示单词、中文释义和词块数量。
/// 点击跳转至对应单词的详情页（含词块实验室）。
class GoldenWordsScreen extends ConsumerWidget {
  const GoldenWordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allWordsAsync = ref.watch(allWordsProvider);

    return Scaffold(
      backgroundColor: AppColors.paperCream,
      appBar: AppBar(
        backgroundColor: AppColors.paperCream,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          '黄金18词核心实验室',
          style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.w500),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppColors.stoneBlack,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: allWordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('加载失败', style: TextStyle(color: AppColors.error)),
        ),
        data: (allWords) {
          final goldenWords =
              allWords
                  .where(
                    (w) => GoldenWordsDataService.goldenWords.contains(
                      w.w.toLowerCase(),
                    ),
                  )
                  .toList()
                ..sort((a, b) {
                  // 按黄金词集合的顺序排列
                  final order = GoldenWordsDataService.goldenWords.toList();
                  return order
                      .indexOf(a.w.toLowerCase())
                      .compareTo(order.indexOf(b.w.toLowerCase()));
                });

          return CustomScrollView(
            slivers: [
              // ── 说明文案 ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.stoneBlack,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('⚡', style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text(
                              '用小词说大话',
                              style: TextStyle(
                                color: AppColors.harvestGold,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Georgia',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '这 18 个核心动词是 Ogden 体系的骨架。掌握它们的词块搭配，你就能用最简单的词表达最复杂的意思。',
                          style: TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── 词汇数量统计 ──────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    '${goldenWords.length} 个核心动词',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),

              // ── 黄金词列表 ────────────────────────────────
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final word = goldenWords[index];
                  final combinationCount =
                      GoldenWordsDataService.getCombinations(word.w).length;
                  return _GoldenWordTile(
                    word: word,
                    combinationCount: combinationCount,
                    allWords: allWords,
                    onTap: () => _navigateToDetail(context, word, allWords),
                  );
                }, childCount: goldenWords.length),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }

  void _navigateToDetail(BuildContext context, Word word, List<Word> allWords) {
    final index = allWords.indexOf(word);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WordDetailScreen(
          word: word,
          wordList: allWords,
          initialIndex: index < 0 ? 0 : index,
        ),
      ),
    );
  }
}

class _GoldenWordTile extends StatelessWidget {
  final Word word;
  final int combinationCount;
  final List<Word> allWords;
  final VoidCallback onTap;

  const _GoldenWordTile({
    required this.word,
    required this.combinationCount,
    required this.allWords,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.outlineVariant, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            // 单词
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        word.w,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppColors.stoneBlack,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // 黄金词标记
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.harvestGold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'GOLDEN',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: AppColors.harvestGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    word.zh,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // 词块数量 + 箭头
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$combinationCount 个词块',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.spiceAmber,
                  ),
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
