import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/quiz_provider.dart';
import 'flashcard_screen.dart';

/// 测验页面
///
/// 包含三个阶段：
/// 1. 配置页：选择题目数量和方向
/// 2. 题目页：显示题目和选项
/// 3. 结果页：显示得分和错题列表
class QuizScreen extends ConsumerStatefulWidget {
  /// 参与测验的词汇列表
  final List<Word> words;

  const QuizScreen({super.key, required this.words});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  // 配置阶段的选择
  int _selectedCount = 10;
  QuizDirection _selectedDirection = QuizDirection.enToZh;

  // 当前是否已开始测验
  QuizConfig? _activeConfig;

  @override
  Widget build(BuildContext context) {
    if (_activeConfig == null) {
      return _buildConfigPage(context);
    }

    final quizState = ref.watch(quizNotifierProvider(_activeConfig!));

    if (quizState.isComplete) {
      return _buildResultPage(context, quizState);
    }

    return _buildQuizPage(context, quizState);
  }

  // ─── 配置页 ───────────────────────────────────────────────────────────────

  Widget _buildConfigPage(BuildContext context) {
    final maxCount = widget.words.length;
    final availableCounts = [10, 20, 50].where((c) => c <= maxCount).toList();
    // 若词汇不足 10 个，至少提供实际数量
    if (availableCounts.isEmpty) availableCounts.add(maxCount);

    // 确保选中的数量在可用范围内
    if (!availableCounts.contains(_selectedCount)) {
      _selectedCount = availableCounts.first;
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
                      '共 ${widget.words.length} 个词汇可用',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // 题目数量选择
            Text(
              '题目数量',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: availableCounts.map((count) {
                final isSelected = _selectedCount == count;
                return ChoiceChip(
                  label: Text('$count 题'),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCount = count),
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            // 题目方向选择
            Text(
              '题目方向',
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
  }) {
    final isSelected = _selectedDirection == direction;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => setState(() => _selectedDirection = direction),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected
              ? colorScheme.primaryContainer.withValues(alpha: 0.3)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? colorScheme.primary : colorScheme.onSurface,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? colorScheme.primary : null,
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
            if (isSelected)
              Icon(Icons.check_circle, color: colorScheme.primary),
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

  // ─── 题目页 ───────────────────────────────────────────────────────────────

  Widget _buildQuizPage(BuildContext context, QuizState state) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final userAnswer = state.currentAnswer;
    final hasAnswered = userAnswer != null;
    final progress = (state.currentIndex + 1) / state.questions.length;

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 方向提示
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
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          state.direction == QuizDirection.enToZh
                              ? question.word.w
                              : question.word.zh,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // 选项列表
                  Expanded(
                    child: ListView.separated(
                      itemCount: question.options.length,
                      separatorBuilder: (context, _) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildOptionButton(
                          context,
                          option: question.options[index],
                          index: index,
                          correctIndex: question.correctIndex,
                          userAnswer: userAnswer,
                          hasAnswered: hasAnswered,
                        );
                      },
                    ),
                  ),
                  // 下一题按钮（答题后显示）
                  if (hasAnswered) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _next(),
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
                          padding: const EdgeInsets.symmetric(vertical: 16),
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
        // 正确答案：forest green
        backgroundColor = AppColors.forestGreen.withValues(alpha: 0.15);
        borderColor = AppColors.forestGreen;
        textColor = AppColors.forestGreen;
        trailingIcon = Icons.check_circle;
      } else if (index == userAnswer) {
        // 用户选错的答案：error 色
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
        padding: const EdgeInsets.all(16),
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
            // 选项序号
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    borderColor?.withValues(alpha: 0.2) ??
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index), // A, B, C, D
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
    ref.read(quizNotifierProvider(_activeConfig!).notifier).answer(optionIndex);

    // 延迟 1 秒后自动跳转下一题
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _next();
      }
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
              Navigator.of(context).pop();
            },
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }

  // ─── 结果页 ───────────────────────────────────────────────────────────────

  Widget _buildResultPage(BuildContext context, QuizState state) {
    final total = state.questions.length;
    final correct = state.correctCount;
    final wrong = state.wrongQuestions;
    final scorePercent = total > 0 ? (correct / total * 100).round() : 0;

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
                          // 得分圆圈
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _getScoreColor(
                                scorePercent,
                              ).withValues(alpha: 0.15),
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
                // 复习错题按钮（仅有错题时显示）
                if (wrong.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _reviewWrongWords(context, wrong),
                      icon: const Icon(Icons.style_outlined),
                      label: const Text('复习错题（Flashcard）'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                // 再来一轮按钮
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _restartQuiz,
                    icon: const Icon(Icons.refresh),
                    label: const Text('再来一轮'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // 返回按钮
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 题目
            Row(
              children: [
                const Icon(Icons.cancel, color: AppColors.error, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    state.direction == QuizDirection.enToZh
                        ? question.word.w
                        : question.word.zh,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 正确答案
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.forestGreen,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  '正确答案：${question.options[question.correctIndex]}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.forestGreen,
                  ),
                ),
              ],
            ),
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
    });
  }

  /// 跳转到 Flashcard 复习错题
  void _reviewWrongWords(
    BuildContext context,
    List<QuizQuestion> wrongQuestions,
  ) {
    final wrongWords = wrongQuestions.map((q) => q.word).toList();
    final flashcardConfig = FlashcardConfig(words: wrongWords);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FlashcardScreen(config: flashcardConfig),
      ),
    );
  }
}
