import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/srs_provider.dart';
import '../../providers/tts_provider.dart';
import '../../providers/word_providers.dart';
import '../../router.dart';

/// 学习进度页面
///
/// 显示：
/// - 圆形进度环（已学习 / 850 百分比）
/// - 连续学习天数（Streak）徽章
/// - 今日待复习数量（来自 SRS）
/// - "开始复习到期词汇"按钮（跳转 FlashcardScreen，srsMode=true）
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressNotifierProvider);
    final allWordsAsync = ref.watch(allWordsProvider);
    final srsAsync = ref.watch(srsNotifierProvider);

    final allWords = allWordsAsync.valueOrNull ?? [];
    final dueCount = srsAsync.isLoading
        ? 0
        : ref.read(srsNotifierProvider.notifier).getDueCount(allWords);

    return Scaffold(
      appBar: AppBar(title: const Text('学习进度')),
      body: progressAsync.when(
        data: (progress) {
          final studiedCount = progress.studiedWords.length;
          const totalCount = 850;
          final percent = totalCount > 0 ? studiedCount / totalCount : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                // 圆形进度环
                _ProgressRing(
                  progress: percent,
                  studiedCount: studiedCount,
                  totalCount: totalCount,
                ),
                const SizedBox(height: 32),
                // 统计卡片行
                Row(
                  children: [
                    // Streak 徽章
                    Expanded(
                      child: _StatCard(
                        icon: Icons.local_fire_department,
                        iconColor: AppColors.spiceAmber,
                        value: '${progress.streakDays}',
                        label: '连续学习天数',
                        sublabel: progress.lastStudyDate != null
                            ? _todayLabel(progress.lastStudyDate!)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 今日待复习
                    Expanded(
                      child: _StatCard(
                        icon: Icons.schedule,
                        iconColor: dueCount > 0
                            ? Theme.of(context).colorScheme.error
                            : AppColors.forestGreen,
                        value: '$dueCount',
                        label: '今日待复习',
                        sublabel: dueCount == 0 ? '今日已完成 ✓' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                // 开始复习按钮
                _buildReviewButton(context, ref, allWords, dueCount),
                const SizedBox(height: 32),
                // TTS 设置
                _TTSSettingsCard(ref: ref),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载进度失败：$e')),
      ),
    );
  }

  /// 今日学习状态标签
  String _todayLabel(String lastStudyDate) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (lastStudyDate == today) return '今日已学习 ✓';
    return '上次：$lastStudyDate';
  }

  /// 复习按钮
  Widget _buildReviewButton(
    BuildContext context,
    WidgetRef ref,
    List<Word> allWords,
    int dueCount,
  ) {
    final hasDue = dueCount > 0;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: hasDue
            ? () => _startSRSReview(context, ref, allWords)
            : null,
        icon: Icon(hasDue ? Icons.play_arrow : Icons.check_circle_outline),
        label: Text(hasDue ? '开始复习到期词汇（$dueCount 个）' : '今日无需复习 ✓'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: hasDue ? null : AppColors.forestGreen,
          disabledBackgroundColor: AppColors.forestGreen.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white,
        ),
      ),
    );
  }

  void _startSRSReview(
    BuildContext context,
    WidgetRef ref,
    List<Word> allWords,
  ) {
    final dueWords = ref
        .read(srsNotifierProvider.notifier)
        .getDueWords(allWords);
    if (dueWords.isEmpty) return;
    context.push(
      AppRoutes.flashcard,
      extra: FlashcardConfig(words: dueWords, srsMode: true),
    );
  }
}

/// 圆形进度环 Widget
///
/// 使用 CustomPaint 绘制，显示已学习/总数百分比。
class _ProgressRing extends StatelessWidget {
  final double progress; // 0.0 ~ 1.0
  final int studiedCount;
  final int totalCount;

  const _ProgressRing({
    required this.progress,
    required this.studiedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final percent = (progress * 100).round();

    return Column(
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: CustomPaint(
            painter: _RingPainter(
              progress: progress,
              ringColor: colorScheme.primary,
              trackColor: colorScheme.surfaceContainerHighest,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$studiedCount / $totalCount',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '已学习词汇',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// 圆形进度环 CustomPainter
class _RingPainter extends CustomPainter {
  final double progress;
  final Color ringColor;
  final Color trackColor;

  const _RingPainter({
    required this.progress,
    required this.ringColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 20) / 2;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // 绘制轨道（完整圆）
    canvas.drawCircle(center, radius, trackPaint);

    // 绘制进度弧（从顶部 -π/2 开始，顺时针）
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.trackColor != trackColor;
}

/// 统计卡片 Widget
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String? sublabel;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (sublabel != null) ...[
              const SizedBox(height: 4),
              Text(
                sublabel!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// TTS 设置卡片
class _TTSSettingsCard extends ConsumerWidget {
  final WidgetRef ref;

  const _TTSSettingsCard({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final settingsAsync = widgetRef.watch(settingsNotifierProvider);
    final settings = settingsAsync.valueOrNull;
    final ttsState = widgetRef.watch(ttsNotifierProvider);

    if (settings == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.volume_up_outlined,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '发音设置',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                // 试听按钮
                if (ttsState.isAvailable)
                  TextButton.icon(
                    onPressed: () {
                      widgetRef
                          .read(ttsNotifierProvider.notifier)
                          .speak('hello');
                    },
                    icon: const Icon(Icons.play_circle_outline, size: 16),
                    label: const Text('试听'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Flashcard 自动播放
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Flashcard 自动朗读',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '翻卡时自动播放单词发音',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: settings.flashcardAutoPlay,
                  onChanged: (v) => widgetRef
                      .read(settingsNotifierProvider.notifier)
                      .setFlashcardAutoPlay(v),
                ),
              ],
            ),
            const Divider(height: 24),

            // 语速
            Row(
              children: [
                Text('语速', style: Theme.of(context).textTheme.bodyMedium),
                const Spacer(),
                Text(
                  _rateLabel(settings.ttsSpeechRate),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Slider(
              value: settings.ttsSpeechRate,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              onChanged: (v) => widgetRef
                  .read(settingsNotifierProvider.notifier)
                  .setTTSSpeechRate(v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '慢',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '快',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // 语言选择
            Row(
              children: [
                Expanded(
                  child: Text(
                    '口音',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en-US', label: Text('美式')),
                    ButtonSegment(value: 'en-GB', label: Text('英式')),
                  ],
                  selected: {settings.ttsLanguage},
                  onSelectionChanged: (s) => widgetRef
                      .read(settingsNotifierProvider.notifier)
                      .setTTSLanguage(s.first),
                  style: ButtonStyle(visualDensity: VisualDensity.compact),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _rateLabel(double rate) {
    if (rate <= 0.2) return '很慢';
    if (rate <= 0.4) return '慢';
    if (rate <= 0.6) return '正常';
    if (rate <= 0.8) return '快';
    return '很快';
  }
}
