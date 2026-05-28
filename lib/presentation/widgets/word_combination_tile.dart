import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/tts_provider.dart';

/// 词块条目 Widget
///
/// 展示一个 [WordCombination] 的完整信息：
/// - 词块短语（大字加粗）
/// - 中文释义
/// - 英文例句
/// - 例句中文翻译
/// - 右侧独立 TTS 播放按钮
class WordCombinationTile extends ConsumerWidget {
  final WordCombination combination;

  const WordCombinationTile({super.key, required this.combination});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ttsState = ref.watch(ttsNotifierProvider);
    final isPlaying =
        ttsState.isPlaying && ttsState.currentWord == combination.phrase;
    final ttsAvailable = ttsState.isAvailable;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outlineVariant, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 左侧内容
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 词块短语
                Text(
                  combination.phrase,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.stoneBlack,
                  ),
                ),
                const SizedBox(height: 4),
                // 中文释义
                Text(
                  combination.meaning,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.spiceAmber,
                  ),
                ),
                const SizedBox(height: 8),
                // 英文例句
                Text(
                  combination.exampleEn,
                  style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.stoneBlack,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                // 例句中文翻译
                Text(
                  combination.exampleCn,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          // 右侧 TTS 按钮
          if (ttsAvailable) ...[
            const SizedBox(width: 12),
            _CombinationTTSButton(
              isPlaying: isPlaying,
              onTap: () async {
                if (isPlaying) {
                  await ref.read(ttsNotifierProvider.notifier).stop();
                } else {
                  await ref
                      .read(ttsNotifierProvider.notifier)
                      .speak(combination.phrase);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _CombinationTTSButton extends StatefulWidget {
  final bool isPlaying;
  final VoidCallback onTap;

  const _CombinationTTSButton({required this.isPlaying, required this.onTap});

  @override
  State<_CombinationTTSButton> createState() => _CombinationTTSButtonState();
}

class _CombinationTTSButtonState extends State<_CombinationTTSButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void didUpdateWidget(_CombinationTTSButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.harvestGold.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.harvestGold.withValues(alpha: 0.3),
          ),
        ),
        child: widget.isPlaying
            ? RotationTransition(
                turns: _controller,
                child: const Icon(
                  Icons.sync,
                  color: AppColors.harvestGold,
                  size: 18,
                ),
              )
            : const Icon(
                Icons.volume_up_outlined,
                color: AppColors.harvestGold,
                size: 18,
              ),
      ),
    );
  }
}
