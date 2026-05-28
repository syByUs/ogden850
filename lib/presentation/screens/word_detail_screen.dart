import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/tts_provider.dart';
import '../widgets/highlighted_example_text.dart';
import '../widgets/word_combination_tile.dart';

class WordDetailScreen extends ConsumerStatefulWidget {
  final Word word;
  final List<Word> wordList;
  final int initialIndex;

  const WordDetailScreen({
    super.key,
    required this.word,
    required this.wordList,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends ConsumerState<WordDetailScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late int _currentIndex;
  late AnimationController _ttsAnimController;
  late Animation<double> _ttsRotation;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _maxIndex);
    _pageController = PageController(
      initialPage: _currentIndex,
      viewportFraction: 1.0,
    );
    _ttsAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _ttsRotation = Tween<double>(begin: 0, end: 1).animate(_ttsAnimController);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ttsAnimController.dispose();
    super.dispose();
  }

  int get _maxIndex =>
      widget.wordList.isNotEmpty ? widget.wordList.length - 1 : 0;

  Word get _currentWord =>
      widget.wordList.isNotEmpty ? widget.wordList[_currentIndex] : widget.word;

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    ref.read(ttsNotifierProvider.notifier).stop();
  }

  Future<void> _toggleTTS() async {
    final ttsState = ref.read(ttsNotifierProvider);
    if (ttsState.isPlaying) {
      await ref.read(ttsNotifierProvider.notifier).stop();
    } else {
      await ref.read(ttsNotifierProvider.notifier).speak(_currentWord.w);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ttsState = ref.watch(ttsNotifierProvider);
    final favoritesAsync = ref.watch(favoritesNotifierProvider);
    final isFavorite =
        favoritesAsync.valueOrNull?.contains(_currentWord.w) ?? false;

    if (ttsState.isPlaying && ttsState.currentWord == _currentWord.w) {
      if (!_ttsAnimController.isAnimating) _ttsAnimController.repeat();
    } else {
      if (_ttsAnimController.isAnimating) {
        _ttsAnimController.stop();
        _ttsAnimController.reset();
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _currentWord.w,
            key: ValueKey(_currentWord.w),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_outline,
              color: isFavorite ? Colors.red : null,
            ),
            tooltip: isFavorite ? 'Unfavorite' : 'Favorite',
            onPressed: () => ref
                .read(favoritesNotifierProvider.notifier)
                .toggle(_currentWord.w),
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.wordList.length > 1)
            _ProgressBar(current: _currentIndex, total: widget.wordList.length),
          Expanded(
            child: widget.wordList.length <= 1
                ? _WordDetailBody(
                    word: _currentWord,
                    ttsState: ttsState,
                    ttsRotation: _ttsRotation,
                    onTTSTap: _toggleTTS,
                  )
                : PageView.builder(
                    controller: _pageController,
                    itemCount: widget.wordList.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      final word = widget.wordList[index];
                      return _WordDetailBody(
                        word: word,
                        ttsState: index == _currentIndex ? ttsState : null,
                        ttsRotation: _ttsRotation,
                        onTTSTap: index == _currentIndex ? _toggleTTS : null,
                      );
                    },
                  ),
          ),
          if (widget.wordList.length > 1)
            _PageIndicator(
              current: _currentIndex,
              total: widget.wordList.length,
            ),
        ],
      ),
    );
  }
}

// ── 进度条 ────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;

  const _ProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: total > 1 ? current / (total - 1) : 1.0,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      minHeight: 3,
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int current;
  final int total;

  const _PageIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        '${current + 1} / $total',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// ── 单词详情主体（CustomScrollView + SliverList）────────────────────

class _WordDetailBody extends StatelessWidget {
  final Word word;
  final TTSState? ttsState;
  final Animation<double> ttsRotation;
  final VoidCallback? onTTSTap;

  const _WordDetailBody({
    required this.word,
    required this.ttsState,
    required this.ttsRotation,
    required this.onTTSTap,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor =
        AppCategoryColors.foreground[word.c] ??
        Theme.of(context).colorScheme.primary;
    final categoryBgColor =
        AppCategoryColors.background[word.c] ??
        categoryColor.withValues(alpha: 0.08);

    return CustomScrollView(
      slivers: [
        // ── 头部：分类标签 + 单词 + 音标 + TTS ──────────────
        SliverToBoxAdapter(
          child: _HeaderSection(
            word: word,
            categoryColor: categoryColor,
            categoryBgColor: categoryBgColor,
            ttsState: ttsState,
            ttsRotation: ttsRotation,
            onTTSTap: onTTSTap,
          ),
        ),

        // ── 中文释义 ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: _SectionCard(
            icon: Icons.translate,
            label: 'Chinese',
            child: Text(
              word.zh,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),

        // ── 英文释义（降低视觉权重）──────────────────────────
        SliverToBoxAdapter(
          child: _SectionCard(
            icon: Icons.menu_book_outlined,
            label: 'Definition',
            child: Text(
              word.en,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
        ),

        // ── 例句 ─────────────────────────────────────────────
        if (word.ex.isNotEmpty)
          SliverToBoxAdapter(
            child: _SectionCard(
              icon: Icons.format_quote_outlined,
              label: 'Example',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: categoryColor.withValues(alpha: 0.15),
                      ),
                    ),
                    child: HighlightedExampleText(
                      text: word.ex,
                      targetWord: word.w,
                      category: word.c,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontStyle: FontStyle.italic,
                        height: 1.6,
                      ),
                    ),
                  ),
                  if (word.exz.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        word.exz,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

        // ── 同义词 ───────────────────────────────────────────
        if (word.s.isNotEmpty)
          SliverToBoxAdapter(
            child: _SectionCard(
              icon: Icons.compare_arrows,
              label: 'Synonyms',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: word.s.map((synonym) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: categoryColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      synonym,
                      style: TextStyle(
                        color: categoryColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

        // ── 降维大杀器 🔥 ────────────────────────────────────
        if (word.advancedReplacements.isNotEmpty)
          SliverToBoxAdapter(child: _AdvancedReplacementsSection(word: word)),

        // ── 万能词块实验室（仅黄金词）────────────────────────
        if (word.isGolden18 && word.combinations.isNotEmpty) ...[
          SliverToBoxAdapter(child: _CombinationsHeader(word: word)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  index == 0 ? 0 : 8,
                  16,
                  index == word.combinations.length - 1 ? 24 : 0,
                ),
                child: WordCombinationTile(
                  combination: word.combinations[index],
                ),
              ),
              childCount: word.combinations.length,
            ),
          ),
        ],

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

// ── 头部区域 ──────────────────────────────────────────────────────

class _HeaderSection extends StatelessWidget {
  final Word word;
  final Color categoryColor;
  final Color categoryBgColor;
  final TTSState? ttsState;
  final Animation<double> ttsRotation;
  final VoidCallback? onTTSTap;

  const _HeaderSection({
    required this.word,
    required this.categoryColor,
    required this.categoryBgColor,
    required this.ttsState,
    required this.ttsRotation,
    required this.onTTSTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying =
        ttsState?.isPlaying == true && ttsState?.currentWord == word.w;
    final ttsAvailable = ttsState?.isAvailable == true;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            categoryBgColor.withValues(alpha: 0.5),
            Theme.of(context).colorScheme.surface,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 分类标签
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: categoryBgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: categoryColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              AppCategoryColors.names[word.c] ?? word.c,
              style: TextStyle(
                color: categoryColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // 单词 + TTS
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.w,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
                    ),
                    if (word.ipa.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        word.ipa,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.5),
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                    // 黄金词标记
                    if (word.isGolden18) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.harvestGold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('⚡', style: TextStyle(fontSize: 11)),
                            const SizedBox(width: 4),
                            Text(
                              'GOLDEN WORD',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: AppColors.harvestGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (ttsAvailable && onTTSTap != null) ...[
                const SizedBox(width: 12),
                _TTSButton(
                  isPlaying: isPlaying,
                  rotationAnimation: ttsRotation,
                  onTap: onTTSTap!,
                  color: categoryColor,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── 通用 Section 卡片 ─────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 14,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.4),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
          const SizedBox(height: 4),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

// ── 降维大杀器版块 ────────────────────────────────────────────────

class _AdvancedReplacementsSection extends StatelessWidget {
  final Word word;

  const _AdvancedReplacementsSection({required this.word});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.spiceAmber.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.spiceAmber.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  '降维大杀器',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.spiceAmber,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '用它替代高级词',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: word.advancedReplacements.map((advanced) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.spiceAmber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.spiceAmber.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    advanced,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.spiceAmber,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 词块实验室标题 ────────────────────────────────────────────────

class _CombinationsHeader extends StatelessWidget {
  final Word word;

  const _CombinationsHeader({required this.word});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          const Text('🧪', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Text(
            '万能词块实验室',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.stoneBlack,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.harvestGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${word.combinations.length} 个词块',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.harvestGold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── TTS 按钮 ──────────────────────────────────────────────────────

class _TTSButton extends StatelessWidget {
  final bool isPlaying;
  final Animation<double> rotationAnimation;
  final VoidCallback onTap;
  final Color color;

  const _TTSButton({
    required this.isPlaying,
    required this.rotationAnimation,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: isPlaying
            ? RotationTransition(
                turns: rotationAnimation,
                child: Icon(Icons.sync, color: color, size: 24),
              )
            : Icon(Icons.volume_up_outlined, color: color, size: 24),
      ),
    );
  }
}
