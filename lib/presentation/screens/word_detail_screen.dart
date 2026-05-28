import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/tts_provider.dart';
import '../widgets/highlighted_example_text.dart';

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
      viewportFraction: 0.92,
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
                ? _buildSingleCard(context, _currentWord, ttsState)
                : PageView.builder(
                    controller: _pageController,
                    itemCount: widget.wordList.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      final word = widget.wordList[index];
                      return _WordCard(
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

  Widget _buildSingleCard(BuildContext context, Word word, TTSState ttsState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: _WordCard(
        word: word,
        ttsState: ttsState,
        ttsRotation: _ttsRotation,
        onTTSTap: _toggleTTS,
      ),
    );
  }
}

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

class _WordCard extends StatelessWidget {
  final Word word;
  final TTSState? ttsState;
  final Animation<double> ttsRotation;
  final VoidCallback? onTTSTap;

  const _WordCard({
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Card(
        elevation: 3,
        shadowColor: categoryColor.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                categoryBgColor.withValues(alpha: 0.4),
                Theme.of(context).colorScheme.surface,
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CategoryChip(
                  category: word.c,
                  color: categoryColor,
                  bgColor: categoryBgColor,
                ),
                const SizedBox(height: 20),
                _WordHeader(
                  word: word,
                  categoryColor: categoryColor,
                  ttsState: ttsState,
                  ttsRotation: ttsRotation,
                  onTTSTap: onTTSTap,
                ),
                const SizedBox(height: 24),
                _CardDivider(color: categoryColor),
                const SizedBox(height: 20),
                _Section(
                  icon: Icons.translate,
                  label: 'Chinese',
                  child: Text(
                    word.zh,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _CardDivider(color: categoryColor),
                const SizedBox(height: 20),
                _Section(
                  icon: Icons.menu_book_outlined,
                  label: 'Definition',
                  child: Text(
                    word.en,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                ),
                if (word.ex.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _CardDivider(color: categoryColor),
                  const SizedBox(height: 20),
                  _ExampleSection(word: word, categoryColor: categoryColor),
                ],
                if (word.s.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _CardDivider(color: categoryColor),
                  const SizedBox(height: 20),
                  _SynonymsSection(word: word, categoryColor: categoryColor),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  final Color color;
  final Color bgColor;

  const _CategoryChip({
    required this.category,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        AppCategoryColors.names[category] ?? category,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _WordHeader extends StatelessWidget {
  final Word word;
  final Color categoryColor;
  final TTSState? ttsState;
  final Animation<double> ttsRotation;
  final VoidCallback? onTTSTap;

  const _WordHeader({
    required this.word,
    required this.categoryColor,
    required this.ttsState,
    required this.ttsRotation,
    required this.onTTSTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying =
        ttsState?.isPlaying == true && ttsState?.currentWord == word.w;
    final ttsAvailable = ttsState?.isAvailable == true;

    return Row(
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
                const SizedBox(height: 6),
                Text(
                  word.ipa,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.55),
                    fontStyle: FontStyle.italic,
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
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;

  const _Section({
    required this.icon,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.45),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _ExampleSection extends StatelessWidget {
  final Word word;
  final Color categoryColor;

  const _ExampleSection({required this.word, required this.categoryColor});

  @override
  Widget build(BuildContext context) {
    return _Section(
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
              border: Border.all(color: categoryColor.withValues(alpha: 0.15)),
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
    );
  }
}

class _SynonymsSection extends StatelessWidget {
  final Word word;
  final Color categoryColor;

  const _SynonymsSection({required this.word, required this.categoryColor});

  @override
  Widget build(BuildContext context) {
    return _Section(
      icon: Icons.compare_arrows,
      label: 'Synonyms',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: word.s.map((synonym) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: categoryColor.withValues(alpha: 0.25)),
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
    );
  }
}

class _CardDivider extends StatelessWidget {
  final Color color;

  const _CardDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Divider(color: color.withValues(alpha: 0.15), thickness: 1);
  }
}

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
