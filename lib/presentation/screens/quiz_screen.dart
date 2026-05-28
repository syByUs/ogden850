import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_theme.dart';
import '../../domain/survival_quiz_data.dart';
import '../../domain/word.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/tts_provider.dart';
import '../../router.dart';

/// 测验页面
///
/// 包含三个阶段：
/// 1. 配置页：选择题目数量和题型（enToZh / zhToEn / survival）
/// 2. 题目页：显示题目和选项，答题后震动 + 色彩反馈
/// 3. 结果页：显示得分和错题列表
class QuizScreen extends ConsumerStatefulWidget {
  final List<Word> words;

  const QuizScreen({super.key, required this.words});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _selectedCount = 10;
  QuizDirection _selectedDirection = QuizDirection.enToZh;
  QuizConfig? _activeConfig;
  // 记录上一题，避免重复播放
  int? _lastSpokenIndex;

  @override
  Widget build(BuildContext context) {
    if (_activeConfig == null) return _buildConfigPage(context);

    final quizState = ref.watch(quizNotifierProvider(_activeConfig!));

    // enToZh 模式下，新题目出现时自动读英文单词
    if (!quizState.isComplete &&
        quizState.direction == QuizDirection.enToZh &&
        quizState.currentQuestion?.word != null &&
        quizState.currentAnswer == null &&
        _lastSpokenIndex != quizState.currentIndex) {
      _lastSpokenIndex = quizState.currentIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(ttsNotifierProvider.notifier)
              .speak(quizState.currentQuestion!.word!.w);
        }
      });
    }

    if (quizState.isComplete) return _buildResultPage(context, quizState);
    return _buildQuizPage(context, quizState);
  }

  Widget _buildConfigPage(BuildContext context) {
    final maxCount = widget.words.length;
    final availableCounts = [10, 20, 50].where((c) => c <= maxCount).toList();
    if (availableCounts.isEmpty) availableCounts.add(maxCount);
    if (!availableCounts.contains(_selectedCount)) {
      _selectedCount = availableCounts.first;
    }

    // 生存题型的可用数量上限为题库大小
    final survivalMax = kSurvivalQuizBank.length;
    final survivalCounts = [10, 12].where((c) => c <= survivalMax).toList();
    if (survivalCounts.isEmpty) survivalCounts.add(survivalMax);

    final isSurvival = _selectedDirection == QuizDirection.survival;
    final displayCounts = isSurvival ? survivalCounts : availableCounts;
    if (!displayCounts.contains(_selectedCount)) {
      _selectedCount = displayCounts.first;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('开始测验')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 词汇数量提示
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.library_books_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isSurvival
                          ? '共 ${kSurvivalQuizBank.length} 道生存场景题'
                          : '共 ${widget.words.length} 个词汇可用',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // 题目数量
            Text(
              '题目数量',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: displayCounts.map((count) {
                final isSelected = _selectedCount == count;
                return ChoiceChip(
                  label: Text('$count 题'),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCount = count),
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // 题型选择
            Text(
              '题目类型',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildDirectionOption(
              context,
              direction: QuizDirection.enToZh,
              title: '看英文选中文',
              subtitle: '题目为英文单词，选项为中文释义',
              icon: Icons.translate,
            ),
            const SizedBox(height: 8),
            _buildDirectionOption(
              context,
              direction: QuizDirection.zhToEn,
              title: '看中文选英文',
              subtitle: '题目为中文释义，选项为英文单词',
              icon: Icons.spellcheck,
            ),
            const SizedBox(height: 8),
            _buildDirectionOption(
              context,
              direction: QuizDirection.survival,
              title: '⚡ 生存降维',
              subtitle: '真实出行场景，用 Ogden 小词应对',
              icon: Icons.travel_explore,
              isHighlight: true,
            ),
            const Spacer(),

            // 开始按钮
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _startQuiz,
                icon: const Icon(Icons.play_arrow),
                label: const Text('开始测验'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionOption(
    BuildContext context, {
    required QuizDirection direction,
    required String title,
    required String subtitle,
    required IconData icon,
    bool isHighlight = false,
  }) {
    final isSelected = _selectedDirection == direction;
    final colorScheme = Theme.of(context).colorScheme;
    final highlightColor = isHighlight ? AppColors.harvestGold : null;
    final activeColor = highlightColor ?? colorScheme.primary;

    return InkWell(
      onTap: () => setState(() {
        _selectedDirection = direction;
        // 切换题型时重置数量
        _selectedCount = direction == QuizDirection.survival ? 10 : 10;
      }),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected
              ? (isHighlight
                    ? AppColors.harvestGold.withValues(alpha: 0.08)
                    : colorScheme.primaryContainer.withValues(alpha: 0.3))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? activeColor : colorScheme.onSurface),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? activeColor : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: activeColor),
          ],
        ),
      ),
    );
  }

  void _startQuiz() {
    setState(() {
      _activeConfig = QuizConfig(
        words: widget.words,
        questionCount: _selectedCount,
        direction: _selectedDirection,
      );
    });
  }

  // ─── 题目页 ───────────────────────────────────────────────────

  Widget _buildQuizPage(BuildContext context, QuizState state) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final userAnswer = state.currentAnswer;
    final hasAnswered = userAnswer != null;
    final progress = (state.currentIndex + 1) / state.questions.length;
    final isSurvival = question.isSurvival;

    return Scaffold(
      appBar: AppBar(
        title: Text('${state.currentIndex + 1} / ${state.questions.length}'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitDialog(context),
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            minHeight: 4,
            color: isSurvival ? AppColors.harvestGold : null,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 题型标签
                  if (isSurvival)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.harvestGold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('⚡', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Text(
                            '生存降维',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.harvestGold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      state.direction == QuizDirection.enToZh
                          ? '选择正确的中文释义'
                          : '选择正确的英文单词',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 16),

                  // 题目卡片
                  Card(
                    color: isSurvival
                        ? AppColors.stoneBlack
                        : Theme.of(context).colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          isSurvival
                              ? question.scenarioCn!
                              : (state.direction == QuizDirection.enToZh
                                    ? question.word!.w
                                    : question.word!.zh),
                          style: isSurvival
                              ? Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppColors.paperCream,
                                  height: 1.6,
                                )
                              : Theme.of(context).textTheme.headlineMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 选项列表
                  Expanded(
                    child: ListView.separated(
                      itemCount: question.options.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _buildOptionButton(
                        context,
                        option: question.options[index],
                        index: index,
                        correctIndex: question.correctIndex,
                        userAnswer: userAnswer,
                        hasAnswered: hasAnswered,
                      ),
                    ),
                  ),

                  // 答错时显示解析（生存题型）
                  if (hasAnswered &&
                      userAnswer != question.correctIndex &&
                      question.explanation != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.forestGreen.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.forestGreen.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('💡', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              question.explanation!,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.forestGreen,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 下一题按钮
                  if (hasAnswered) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _next,
                        icon: Icon(
                          state.currentIndex + 1 >= state.questions.length
                              ? Icons.check
                              : Icons.arrow_forward,
                        ),
                        label: Text(
                          state.currentIndex + 1 >= state.questions.length
                              ? '查看结果'
                              : '下一题',
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(
    BuildContext context, {
    required String option,
    required int index,
    required int correctIndex,
    required int? userAnswer,
    required bool hasAnswered,
  }) {
    Color? backgroundColor;
    Color? borderColor;
    Color? textColor;
    IconData? trailingIcon;

    if (hasAnswered) {
      if (index == correctIndex) {
        backgroundColor = AppColors.forestGreen.withValues(alpha: 0.12);
        borderColor = AppColors.forestGreen;
        textColor = AppColors.forestGreen;
        trailingIcon = Icons.check_circle;
      } else if (index == userAnswer) {
        backgroundColor = Theme.of(
          context,
        ).colorScheme.errorContainer.withValues(alpha: 0.4);
        borderColor = Theme.of(context).colorScheme.error;
        textColor = Theme.of(context).colorScheme.error;
        trailingIcon = Icons.cancel;
      }
    }

    return InkWell(
      onTap: hasAnswered ? null : () => _answer(index),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor ?? Theme.of(context).colorScheme.outline,
            width: borderColor != null ? 2 : 1,
          ),
          color: backgroundColor,
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    borderColor?.withValues(alpha: 0.15) ??
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                        textColor ??
                        Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                option,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: textColor,
                  fontWeight: hasAnswered && index == correctIndex
                      ? FontWeight.bold
                      : null,
                ),
              ),
            ),
            if (trailingIcon != null)
              Icon(trailingIcon, color: borderColor, size: 20),
          ],
        ),
      ),
    );
  }

  void _answer(int optionIndex) {
    if (_activeConfig == null) return;
    final notifier = ref.read(quizNotifierProvider(_activeConfig!).notifier);
    notifier.answer(optionIndex);

    // 震动反馈
    final state = ref.read(quizNotifierProvider(_activeConfig!));
    final question = state.currentQuestion;
    if (question != null) {
      if (optionIndex == question.correctIndex) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    }

    // 延迟 1.2 秒后自动跳转（生存题型稍长，让用户看解析）
    final delay =
        question?.isSurvival == true && optionIndex != question?.correctIndex
        ? const Duration(milliseconds: 2500)
        : const Duration(milliseconds: 1200);

    Future.delayed(delay, () {
      if (mounted) _next();
    });
  }

  Future<void> _next() async {
    if (_activeConfig == null) return;
    await ref.read(quizNotifierProvider(_activeConfig!).notifier).next();
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出测验'),
        content: const Text('确定要退出当前测验吗？进度将不会保存。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('继续测验'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }

  // ─── 结果页 ───────────────────────────────────────────────────

  Widget _buildResultPage(BuildContext context, QuizState state) {
    final total = state.questions.length;
    final correct = state.correctCount;
    final wrong = state.wrongQuestions;
    final scorePercent = total > 0 ? (correct / total * 100).round() : 0;
    final isSurvival = state.direction == QuizDirection.survival;

    return Scaffold(
      appBar: AppBar(
        title: const Text('测验结果'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 得分卡片
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _getScoreColor(
                                scorePercent,
                              ).withValues(alpha: 0.12),
                            ),
                            child: Center(
                              child: Text(
                                '$scorePercent%',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: _getScoreColor(scorePercent),
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _getScoreMessage(scorePercent),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '答对 $correct / $total 题',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          if (isSurvival) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.harvestGold.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '⚡ 生存降维测验',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.harvestGold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // 错题列表
                  if (wrong.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      '错题列表（${wrong.length} 题）',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...wrong.map(
                      (q) => _buildWrongQuestionCard(context, q, state),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 底部按钮
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // 复习错题（仅普通题型有 word）
                if (wrong.isNotEmpty && !isSurvival) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _reviewWrongWords(context, wrong),
                      icon: const Icon(Icons.style_outlined),
                      label: const Text('复习错题（Flashcard）'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _restartQuiz,
                    icon: const Icon(Icons.refresh),
                    label: const Text('再来一轮'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('返回'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWrongQuestionCard(
    BuildContext context,
    QuizQuestion question,
    QuizState state,
  ) {
    final isSurvival = question.isSurvival;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cancel, color: AppColors.error, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isSurvival
                        ? question.scenarioCn!
                        : (state.direction == QuizDirection.enToZh
                              ? question.word!.w
                              : question.word!.zh),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: isSurvival ? 3 : 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.forestGreen,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '正确答案：${question.options[question.correctIndex]}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.forestGreen,
                    ),
                  ),
                ),
              ],
            ),
            if (isSurvival && question.explanation != null) ...[
              const SizedBox(height: 6),
              Text(
                question.explanation!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int percent) {
    if (percent >= 80) return AppColors.forestGreen;
    if (percent >= 60) return AppColors.spiceAmber;
    return AppColors.error;
  }

  String _getScoreMessage(int percent) {
    if (percent >= 90) return '太棒了！';
    if (percent >= 80) return '很不错！';
    if (percent >= 60) return '继续加油！';
    return '需要多练习';
  }

  void _restartQuiz() {
    if (_activeConfig != null) {
      ref.invalidate(quizNotifierProvider(_activeConfig!));
    }
    setState(() {
      _activeConfig = null;
      _lastSpokenIndex = null;
    });
  }

  void _reviewWrongWords(
    BuildContext context,
    List<QuizQuestion> wrongQuestions,
  ) {
    final wrongWords = wrongQuestions
        .where((q) => q.word != null)
        .map((q) => q.word!)
        .toList();
    if (wrongWords.isEmpty) return;
    context.push(
      AppRoutes.flashcard,
      extra: FlashcardConfig(words: wrongWords),
    );
  }
}
