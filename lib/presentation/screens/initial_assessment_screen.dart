import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../providers/assessment_provider.dart';
import '../../providers/word_providers.dart';

/// 冷启动评估界面
///
/// 首次启动时展示 Tinder 式卡片滑动评估（20词），
/// 完成后进入结算动画页，最终跳转主界面。
class InitialAssessmentScreen extends ConsumerStatefulWidget {
  const InitialAssessmentScreen({super.key});

  @override
  ConsumerState<InitialAssessmentScreen> createState() =>
      _InitialAssessmentScreenState();
}

class _InitialAssessmentScreenState
    extends ConsumerState<InitialAssessmentScreen>
    with TickerProviderStateMixin {
  // ── 滑动动画 ──────────────────────────────────────────────────
  late AnimationController _swipeController;
  late Animation<double> _swipeX;
  late Animation<double> _swipeRotate;
  late Animation<double> _swipeOpacity;

  double _dragX = 0;
  bool _isDragging = false;
  bool _isAnimating = false;

  // ── 结算动画 ──────────────────────────────────────────────────
  late AnimationController _settleController;
  late Animation<double> _ringProgress;
  late Animation<int> _counterValue;
  late Animation<double> _titleFade;
  late Animation<double> _textFade;
  late Animation<double> _buttonFade;

  @override
  void initState() {
    super.initState();

    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _settleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _swipeX = Tween<double>(begin: 0, end: 0).animate(_swipeController);
    _swipeRotate = Tween<double>(begin: 0, end: 0).animate(_swipeController);
    _swipeOpacity = Tween<double>(begin: 1, end: 0).animate(_swipeController);
  }

  @override
  void dispose() {
    _swipeController.dispose();
    _settleController.dispose();
    super.dispose();
  }

  void _initSettleAnimations(int knownCount) {
    final masteryBase = AssessmentNotifier.computeMasteryBase(knownCount);

    _titleFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _settleController,
        curve: const Interval(0.07, 0.35, curve: Curves.easeOut),
      ),
    );

    _ringProgress = Tween<double>(begin: 0, end: masteryBase / 850).animate(
      CurvedAnimation(
        parent: _settleController,
        curve: const Interval(0.21, 0.93, curve: Curves.easeOutCubic),
      ),
    );

    _counterValue = IntTween(begin: 0, end: masteryBase).animate(
      CurvedAnimation(
        parent: _settleController,
        curve: const Interval(0.21, 0.93, curve: Curves.easeOutExpo),
      ),
    );

    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _settleController,
        curve: const Interval(0.43, 0.71, curve: Curves.easeOut),
      ),
    );

    _buttonFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _settleController,
        curve: const Interval(0.57, 0.86, curve: Curves.easeOut),
      ),
    );

    _settleController.forward();
  }

  // ── 手势处理 ──────────────────────────────────────────────────

  void _onDragStart(DragStartDetails details) {
    if (_isAnimating) return;
    setState(() {
      _isDragging = true;
      _dragX = 0;
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging || _isAnimating) return;
    setState(() => _dragX += details.delta.dx);
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isDragging || _isAnimating) return;
    _isDragging = false;

    if (_dragX.abs() > 100) {
      _triggerSwipe(_dragX > 0);
    } else {
      // 弹回
      setState(() => _dragX = 0);
    }
  }

  void _triggerSwipe(bool isRight) {
    if (_isAnimating) return;
    _isAnimating = true;

    final targetX = isRight ? 600.0 : -600.0;
    final targetRotate = isRight ? 0.52 : -0.52; // ~30 degrees in radians

    _swipeX = Tween<double>(
      begin: _dragX,
      end: targetX,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));
    _swipeRotate = Tween<double>(
      begin: _dragX * 0.001,
      end: targetRotate,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));
    _swipeOpacity = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));

    _swipeController.forward(from: 0).then((_) {
      final assessState = ref.read(assessmentProvider).valueOrNull;
      if (assessState == null) return;

      final currentWord = assessState.sampleWords[assessState.currentIndex];
      if (isRight) {
        ref.read(assessmentProvider.notifier).swipeRight(currentWord.w);
      } else {
        ref.read(assessmentProvider.notifier).swipeLeft();
      }

      // 检查是否进入结算
      final newState = ref.read(assessmentProvider).valueOrNull;
      if (newState != null && newState.isSettling) {
        _initSettleAnimations(newState.knownWords.length);
      }

      setState(() {
        _dragX = 0;
        _isAnimating = false;
      });
    });
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final assessAsync = ref.watch(assessmentProvider);
    final allWordsAsync = ref.watch(allWordsProvider);

    return assessAsync.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.paperCream,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _buildErrorPage(context),
      data: (assessState) {
        // 初始化样本
        if (assessState.sampleWords.isEmpty) {
          allWordsAsync.whenData((words) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(assessmentProvider.notifier).initSample(words);
            });
          });
          return const Scaffold(
            backgroundColor: AppColors.paperCream,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (assessState.isSettling) {
          return _buildSettlePage(context, assessState);
        }

        return _buildSwipePage(context, assessState);
      },
    );
  }

  // ── 滑动评估页 ────────────────────────────────────────────────

  Widget _buildSwipePage(BuildContext context, AssessmentState state) {
    final currentIndex = state.currentIndex;
    final total = state.sampleWords.length;
    final progress = (currentIndex + 1) / total;
    final currentWord = state.sampleWords[currentIndex];
    final nextWord = currentIndex + 1 < total
        ? state.sampleWords[currentIndex + 1]
        : null;

    // 计算拖拽时的提示透明度
    final hintOpacity = (_dragX.abs() / 120).clamp(0.0, 1.0);
    final showRight = _dragX > 10;
    final showLeft = _dragX < -10;

    return Scaffold(
      backgroundColor: AppColors.paperCream,
      body: SafeArea(
        child: Column(
          children: [
            // ── AppBar ──────────────────────────────────────────
            _buildAppBar(context, state),
            const Divider(height: 1, thickness: 1),

            // ── 进度条 ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 2,
                      backgroundColor: AppColors.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.stoneBlack,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${currentIndex + 1} / $total WORDS',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // ── 卡片堆叠区 ──────────────────────────────────────
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 背景卡片（下一个词）
                        if (nextWord != null)
                          Transform.scale(
                            scale: 0.95,
                            child: Transform.translate(
                              offset: const Offset(0, 16),
                              child: Opacity(
                                opacity: 0.8,
                                child: _buildCard(
                                  nextWord.w,
                                  isBackground: true,
                                ),
                              ),
                            ),
                          ),

                        // 前景卡片（当前词）
                        GestureDetector(
                          onHorizontalDragStart: _onDragStart,
                          onHorizontalDragUpdate: _onDragUpdate,
                          onHorizontalDragEnd: _onDragEnd,
                          child: AnimatedBuilder(
                            animation: _swipeController,
                            builder: (context, child) {
                              final x = _isAnimating ? _swipeX.value : _dragX;
                              final rotate = _isAnimating
                                  ? _swipeRotate.value
                                  : _dragX * 0.0008;
                              final opacity = _isAnimating
                                  ? _swipeOpacity.value
                                  : 1.0;

                              return Transform(
                                transform: Matrix4.identity()
                                  ..translate(x, 0.0)
                                  ..rotateZ(rotate),
                                alignment: Alignment.bottomCenter,
                                child: Opacity(
                                  opacity: opacity,
                                  child: Stack(
                                    children: [
                                      _buildCard(currentWord.w),
                                      // "Unseen" 标签（左滑提示）
                                      if (showLeft || _isAnimating)
                                        Positioned(
                                          left: 20,
                                          top: 28,
                                          child: Transform.rotate(
                                            angle: -0.26, // -15 degrees
                                            child: Opacity(
                                              opacity: _isAnimating
                                                  ? 1.0
                                                  : hintOpacity,
                                              child: _buildHintLabel(
                                                'UNSEEN',
                                                AppColors.error,
                                              ),
                                            ),
                                          ),
                                        ),
                                      // "Known" 标签（右滑提示）
                                      if (showRight || _isAnimating)
                                        Positioned(
                                          right: 20,
                                          top: 28,
                                          child: Transform.rotate(
                                            angle: 0.26, // 15 degrees
                                            child: Opacity(
                                              opacity: _isAnimating
                                                  ? 1.0
                                                  : hintOpacity,
                                              child: _buildHintLabel(
                                                'KNOWN',
                                                AppColors.forestGreen,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── 底部按钮 ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      label: 'UNSEEN',
                      icon: Icons.close,
                      iconColor: AppColors.error,
                      isDark: false,
                      onTap: () => _triggerSwipe(false),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionButton(
                      label: 'KNOWN',
                      icon: Icons.check,
                      iconColor: AppColors.paperCream,
                      isDark: true,
                      onTap: () => _triggerSwipe(true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AssessmentState state) {
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.close),
              color: AppColors.stoneBlack,
              onPressed: () async {
                await ref.read(assessmentProvider.notifier).skipAssessment();
              },
            ),
          ),
          const Text(
            'Basic English',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.stoneBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String word, {bool isBackground = false}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stoneBlack.withValues(alpha: 0.05)),
        boxShadow: isBackground
            ? null
            : [
                BoxShadow(
                  color: AppColors.stoneBlack.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Center(
        child: Text(
          word,
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 40,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.4,
            color: isBackground
                ? AppColors.surfaceContainerHighest
                : AppColors.stoneBlack,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildHintLabel(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: color,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color iconColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.stoneBlack
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: isDark
              ? null
              : Border.all(color: AppColors.stoneBlack.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: AppColors.stoneBlack.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: isDark ? AppColors.paperCream : AppColors.stoneBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 结算页 ────────────────────────────────────────────────────

  Widget _buildSettlePage(BuildContext context, AssessmentState state) {
    final knownCount = state.knownWords.length;
    final masteryBase = AssessmentNotifier.computeMasteryBase(knownCount);
    final percentage = masteryBase / 850;

    return Scaffold(
      backgroundColor: AppColors.paperCream,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _settleController,
          builder: (context, _) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── 标题 ──────────────────────────────────
                    Opacity(
                      opacity: _titleFade.value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - _titleFade.value)),
                        child: const Text(
                          "You're off to a great start!",
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 32,
                            fontWeight: FontWeight.w500,
                            color: AppColors.stoneBlack,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // ── 圆环进度图 ────────────────────────────
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(240, 240),
                            painter: _RingPainter(
                              progress: _ringProgress.value,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${_counterValue.value}',
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 48,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.stoneBlack,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'WORDS\nMASTERED',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2.0,
                                  color: AppColors.onSurfaceVariant,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),

                    // ── 说明文案 ──────────────────────────────
                    Opacity(
                      opacity: _textFade.value,
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            color: AppColors.onSurfaceVariant,
                            height: 1.6,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'Based on your assessment, you already know about ',
                            ),
                            TextSpan(
                              text: '$masteryBase',
                              style: const TextStyle(
                                color: AppColors.stoneBlack,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' of the 850 core words. Your journey to survival English is ',
                            ),
                            TextSpan(
                              text: '${(percentage * 100).round()}%',
                              style: const TextStyle(
                                color: AppColors.stoneBlack,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' complete!'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // ── 按钮 ──────────────────────────────────
                    Opacity(
                      opacity: _buttonFade.value,
                      child: SizedBox(
                        width: double.infinity,
                        child: _EnterButton(
                          onTap: () async {
                            await ref
                                .read(assessmentProvider.notifier)
                                .completeAssessment();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── 错误页 ────────────────────────────────────────────────────

  Widget _buildErrorPage(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paperCream,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              const Text(
                '加载词汇数据失败',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColors.stoneBlack,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await ref
                        .read(assessmentProvider.notifier)
                        .skipAssessment();
                  },
                  child: const Text('跳过评估，直接进入'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 圆环进度 CustomPainter ────────────────────────────────────────

class _RingPainter extends CustomPainter {
  final double progress;

  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 3.0;

    // 背景轨道
    final trackPaint = Paint()
      ..color = AppColors.surfaceContainerHighest
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    // 进度弧（金色渐变模拟：使用 harvestGold）
    final progressPaint = Paint()
      ..color = AppColors.harvestGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 1
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // 从顶部开始
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ── Enter 按钮（hover 效果）────────────────────────────────────────

class _EnterButton extends StatefulWidget {
  final VoidCallback onTap;

  const _EnterButton({required this.onTap});

  @override
  State<_EnterButton> createState() => _EnterButtonState();
}

class _EnterButtonState extends State<_EnterButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
        color: _isPressed ? AppColors.spiceAmber : AppColors.stoneBlack,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ENTER SURVIVAL ARSENAL',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.0,
                color: AppColors.paperCream,
              ),
            ),
            const SizedBox(width: 16),
            AnimatedSlide(
              offset: _isPressed ? const Offset(0.2, 0) : Offset.zero,
              duration: const Duration(milliseconds: 200),
              child: const Icon(
                Icons.arrow_forward,
                color: AppColors.paperCream,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
