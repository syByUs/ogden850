import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/tts_provider.dart';

/// Flashcard 学习页面
///
/// 接收 [FlashcardConfig] 参数，展示可翻转的抽认卡，支持 SRS 集成和 TTS 自动播放。
class FlashcardScreen extends ConsumerStatefulWidget {
  final FlashcardConfig config;

  const FlashcardScreen({super.key, required this.config});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;

  // 记录上一张卡片，用于检测卡片切换时触发 TTS
  Word? _lastCard;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// 同步动画控制器与 Provider 状态
  void _syncAnimation(bool isFlipped) {
    if (isFlipped && _animationController.value < 0.5) {
      _animationController.forward();
    } else if (!isFlipped && _animationController.value > 0.5) {
      _animationController.reverse();
    }
  }

  /// 触发翻转
  void _flip() {
    ref.read(flashcardNotifierProvider(widget.config).notifier).flip();
  }

  /// 标记认识
  Future<void> _markKnown() async {
    await ref
        .read(flashcardNotifierProvider(widget.config).notifier)
        .markKnown();
  }

  /// 标记不认识
  Future<void> _markUnknown() async {
    await ref
        .read(flashcardNotifierProvider(widget.config).notifier)
        .markUnknown();
  }

  /// 重新开始一轮（重新创建 provider）
  void _restart() {
    ref.invalidate(flashcardNotifierProvider(widget.config));
    _animationController.reset();
    _lastCard = null;
  }

  @override
  Widget build(BuildContext context) {
    final flashcardState = ref.watch(flashcardNotifierProvider(widget.config));
    final settingsAsync = ref.watch(settingsNotifierProvider);
    final settings = settingsAsync.valueOrNull;

    // 同步翻转动画
    _syncAnimation(flashcardState.isFlipped);

    // 检测卡片切换，自动播放 TTS
    final currentCard = flashcardState.currentCard;
    if (currentCard != null &&
        currentCard != _lastCard &&
        !flashcardState.isComplete) {
      _lastCard = currentCard;
      if (settings?.flashcardAutoPlay == true) {
        // 延迟一帧后播放，避免在 build 中直接触发副作用
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(ttsNotifierProvider.notifier).speak(currentCard.w);
          }
        });
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcard'),
        actions: [
          if (!flashcardState.isComplete)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${flashcardState.totalCount - flashcardState.deck.length + (flashcardState.deck.isNotEmpty ? 1 : 0)} / ${flashcardState.totalCount}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
        ],
      ),
      body: flashcardState.isComplete
          ? _buildResultPage(context, flashcardState)
          : _buildCardPage(context, flashcardState),
    );
  }

  /// 构建卡片学习页
  Widget _buildCardPage(BuildContext context, FlashcardState state) {
    final card = state.currentCard;
    if (card == null) return const SizedBox.shrink();

    final progress =
        (state.totalCount - state.deck.length + 1) / state.totalCount;

    return Column(
      children: [
        // 进度条
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest,
          minHeight: 4,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // 进度文字
                Text(
                  '${state.totalCount - state.deck.length + 1} / ${state.totalCount}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                // 卡片区域（可点击翻转）
                Expanded(
                  child: GestureDetector(
                    onTap: state.isFlipped ? null : _flip,
                    child: _FlashcardWidget(
                      card: card,
                      flipAnimation: _flipAnimation,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // 手动 TTS 按钮（始终可用）
                _buildTTSRow(context, card),
                const SizedBox(height: 24),
                // 按钮区域
                if (!state.isFlipped)
                  _buildFlipHint(context)
                else
                  _buildActionButtons(context),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 手动 TTS 播放行
  Widget _buildTTSRow(BuildContext context, Word card) {
    final ttsState = ref.watch(ttsNotifierProvider);
    if (!ttsState.isAvailable) return const SizedBox.shrink();
    final isPlaying = ttsState.isPlaying && ttsState.currentWord == card.w;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.outlined(
          onPressed: () {
            if (isPlaying) {
              ref.read(ttsNotifierProvider.notifier).stop();
            } else {
              ref.read(ttsNotifierProvider.notifier).speak(card.w);
            }
          },
          icon: Icon(
            isPlaying ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
          ),
          tooltip: isPlaying ? '停止' : '朗读单词',
        ),
        const SizedBox(width: 8),
        Text(
          card.w,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// 翻转提示
  Widget _buildFlipHint(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.touch_app_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          '点击卡片查看释义',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// 认识/不认识按钮
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _markUnknown,
            icon: Icon(Icons.close, color: Theme.of(context).colorScheme.error),
            label: Text(
              '不认识 ✗',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Theme.of(context).colorScheme.error),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FilledButton.icon(
            onPressed: _markKnown,
            icon: const Icon(Icons.check),
            label: const Text('认识 ✓'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forestGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 构建结果统计页
  Widget _buildResultPage(BuildContext context, FlashcardState state) {
    final knownCount = state.known.length;
    final unknownCount = state.unknown.length;
    final total = state.totalCount;
    final knownPercent = total > 0 ? (knownCount / total * 100).round() : 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 完成图标
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.forestGreen.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: AppColors.forestGreen,
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '本轮学习完成！',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            // 统计卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildStatRow(context, '总计', '$total 张', Icons.layers),
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      '认识',
                      '$knownCount 张 ($knownPercent%)',
                      Icons.check_circle,
                      color: AppColors.forestGreen,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      context,
                      '不认识',
                      '$unknownCount 张',
                      Icons.cancel,
                      color: AppColors.error,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // 再来一轮按钮
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh),
                label: const Text('再来一轮'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // 返回按钮
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('返回'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color ?? Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// 可翻转的 Flashcard Widget
///
/// 使用 AnimationController + Transform 实现 3D 翻转效果。
/// 正面：英文单词 + IPA 音标 + 点击提示
/// 背面：中文释义 + 英文释义 + 例句
class _FlashcardWidget extends StatelessWidget {
  final Word card;
  final Animation<double> flipAnimation;

  const _FlashcardWidget({required this.card, required this.flipAnimation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: flipAnimation,
      builder: (context, child) {
        // 翻转角度（0 → π）
        final angle = flipAnimation.value * math.pi;
        // 前半段显示正面，后半段显示背面
        final showFront = angle < math.pi / 2;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // 透视
            ..rotateY(angle),
          child: showFront
              ? _buildFront(context)
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(math.pi),
                  child: _buildBack(context),
                ),
        );
      },
    );
  }

  /// 卡片正面：英文单词 + IPA 音标
  Widget _buildFront(BuildContext context) {
    final categoryColor =
        AppCategoryColors.foreground[card.c] ??
        Theme.of(context).colorScheme.primary;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              categoryColor.withValues(alpha: 0.05),
              categoryColor.withValues(alpha: 0.15),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 分类标签
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppCategoryColors.names[card.c] ?? card.c,
                  style: TextStyle(
                    color: categoryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // 英文单词（大字体）
              Text(
                card.w,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: categoryColor,
                ),
                textAlign: TextAlign.center,
              ),
              // IPA 音标
              if (card.ipa.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  card.ipa,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 32),
              // 点击提示
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '点击翻转',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 卡片背面：中文释义 + 英文释义 + 例句
  Widget _buildBack(BuildContext context) {
    final categoryColor =
        AppCategoryColors.foreground[card.c] ??
        Theme.of(context).colorScheme.primary;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              categoryColor.withValues(alpha: 0.08),
              categoryColor.withValues(alpha: 0.18),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 单词标题（小字）
              Center(
                child: Text(
                  card.w,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: categoryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // 中文释义
              _buildSection(
                context,
                icon: Icons.translate,
                label: '中文释义',
                content: card.zh,
                contentStyle: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              // 英文释义
              _buildSection(
                context,
                icon: Icons.menu_book_outlined,
                label: 'Definition',
                content: card.en,
              ),
              if (card.ex.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                // 例句
                _buildSection(
                  context,
                  icon: Icons.format_quote_outlined,
                  label: 'Example',
                  content: '"${card.ex}"',
                  contentStyle: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                ),
                if (card.exz.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 28),
                    child: Text(
                      card.exz,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String content,
    TextStyle? contentStyle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          content,
          style:
              contentStyle ??
              Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
      ],
    );
  }
}
