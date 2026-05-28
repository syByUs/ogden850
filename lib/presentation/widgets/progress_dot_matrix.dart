import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../domain/srs_entry.dart';
import '../../domain/word.dart';

/// 850 词进度点阵墙
///
/// 25 列 × 34 行 = 850 个微型方格，每格对应一个 Ogden 词汇。
/// - masteryLevel = 0 或无记录 → 灰色
/// - masteryLevel 1–4 → 绿色
/// - masteryLevel = 5 → 金色
///
/// 使用 [RepaintBoundary] + [CustomPainter] 绘制，性能高效。
/// 点击格子通过 [OverlayEntry] 显示悬浮气泡（单词 + 中文释义）。
class ProgressDotMatrix extends StatefulWidget {
  final List<Word> words;
  final Map<String, SRSEntry> srsData;

  const ProgressDotMatrix({
    super.key,
    required this.words,
    required this.srsData,
  });

  @override
  State<ProgressDotMatrix> createState() => _ProgressDotMatrixState();
}

class _ProgressDotMatrixState extends State<ProgressDotMatrix> {
  OverlayEntry? _tooltipEntry;

  static const int _cols = 25;
  static const int _rows = 34;
  static const double _dotSize = 9.0;
  static const double _gap = 2.0;
  static const double _cellSize = _dotSize + _gap;

  double get _matrixWidth => _cols * _cellSize - _gap;
  double get _matrixHeight => _rows * _cellSize - _gap;

  @override
  void dispose() {
    _removeTooltip();
    super.dispose();
  }

  void _removeTooltip() {
    _tooltipEntry?.remove();
    _tooltipEntry = null;
  }

  void _onTapDown(TapDownDetails details) {
    final localPos = details.localPosition;
    final col = (localPos.dx / _cellSize).floor();
    final row = (localPos.dy / _cellSize).floor();

    if (col < 0 || col >= _cols || row < 0 || row >= _rows) return;

    final index = row * _cols + col;
    if (index >= widget.words.length) return;

    final word = widget.words[index];
    _showTooltip(details.globalPosition, word);
  }

  void _showTooltip(Offset globalPos, Word word) {
    _removeTooltip();

    final overlay = Overlay.of(context);
    final screenSize = MediaQuery.of(context).size;

    // 计算气泡位置，避免超出屏幕
    double left = globalPos.dx - 60;
    double top = globalPos.dy - 72;
    if (left < 8) left = 8;
    if (left + 120 > screenSize.width - 8) left = screenSize.width - 128;
    if (top < 8) top = globalPos.dy + 16;

    _tooltipEntry = OverlayEntry(
      builder: (_) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _removeTooltip,
        child: Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.stoneBlack,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.stoneBlack.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.w,
                        style: const TextStyle(
                          color: AppColors.paperCream,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Georgia',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        word.zh,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(_tooltipEntry!);

    // 2 秒后自动消失
    Future.delayed(const Duration(seconds: 2), _removeTooltip);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTapDown: _onTapDown,
        child: SizedBox(
          width: _matrixWidth,
          height: _matrixHeight,
          child: CustomPaint(
            painter: _DotMatrixPainter(
              words: widget.words,
              srsData: widget.srsData,
              cols: _cols,
              dotSize: _dotSize,
              gap: _gap,
            ),
          ),
        ),
      ),
    );
  }
}

class _DotMatrixPainter extends CustomPainter {
  final List<Word> words;
  final Map<String, SRSEntry> srsData;
  final int cols;
  final double dotSize;
  final double gap;

  const _DotMatrixPainter({
    required this.words,
    required this.srsData,
    required this.cols,
    required this.dotSize,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = dotSize + gap;
    final radius = dotSize / 2;

    final greyPaint = Paint()..color = AppColors.surfaceContainerHighest;
    final greenPaint = Paint()
      ..color = AppColors.forestGreen.withValues(alpha: 0.7);
    final goldPaint = Paint()..color = AppColors.harvestGold;

    for (int i = 0; i < words.length; i++) {
      final col = i % cols;
      final row = i ~/ cols;
      final cx = col * cellSize + radius;
      final cy = row * cellSize + radius;
      final center = Offset(cx, cy);

      final entry = srsData[words[i].w];
      final level = entry?.masteryLevel ?? 0;

      Paint paint;
      if (level == 0) {
        paint = greyPaint;
      } else if (level >= 5) {
        paint = goldPaint;
      } else {
        paint = greenPaint;
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: dotSize, height: dotSize),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DotMatrixPainter oldDelegate) =>
      oldDelegate.srsData != srsData || oldDelegate.words != words;
}
