import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/survival_quiz_data.dart';
import '../domain/word.dart';
import 'progress_provider.dart';

/// 测验题目方向 / 题型
enum QuizDirection {
  enToZh, // 看英文选中文
  zhToEn, // 看中文选英文
  survival, // 生存降维题型
}

/// 测验配置
class QuizConfig {
  final List<Word> words;
  final int questionCount; // 10 / 20 / 50
  final QuizDirection direction;
  // 生存降维题型时使用，传入预设题库（null 则使用默认题库）
  final List<SurvivalQuizQuestion>? survivalQuestions;

  const QuizConfig({
    required this.words,
    required this.questionCount,
    required this.direction,
    this.survivalQuestions,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizConfig &&
          runtimeType == other.runtimeType &&
          questionCount == other.questionCount &&
          direction == other.direction &&
          _listEquals(words, other.words);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(words), questionCount, direction);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// 测验题目
class QuizQuestion {
  final Word? word; // 题目对应的单词（生存题型为 null）
  final List<String> options; // 4 个选项（已随机打乱）
  final int correctIndex; // 正确答案在 options 中的索引
  final String? scenarioCn; // 生存题型的中文场景题干
  final String? explanation; // 生存题型的答案解析

  const QuizQuestion({
    this.word,
    required this.options,
    required this.correctIndex,
    this.scenarioCn,
    this.explanation,
  });

  bool get isSurvival => scenarioCn != null;
}

/// 测验状态
class QuizState {
  final List<QuizQuestion> questions;
  final int currentIndex;
  final List<int?> answers; // 用户答案（null 表示未答）
  final bool isComplete;
  final QuizDirection direction;

  const QuizState({
    required this.questions,
    required this.currentIndex,
    required this.answers,
    required this.isComplete,
    required this.direction,
  });

  /// 当前题目
  QuizQuestion? get currentQuestion =>
      questions.isNotEmpty && currentIndex < questions.length
      ? questions[currentIndex]
      : null;

  /// 当前题目的用户答案
  int? get currentAnswer => answers.isNotEmpty && currentIndex < answers.length
      ? answers[currentIndex]
      : null;

  /// 正确题数
  int get correctCount {
    int count = 0;
    for (int i = 0; i < questions.length; i++) {
      if (i < answers.length &&
          answers[i] != null &&
          answers[i] == questions[i].correctIndex) {
        count++;
      }
    }
    return count;
  }

  /// 错题列表（答错的题目）
  List<QuizQuestion> get wrongQuestions {
    final result = <QuizQuestion>[];
    for (int i = 0; i < questions.length; i++) {
      if (i < answers.length &&
          answers[i] != null &&
          answers[i] != questions[i].correctIndex) {
        result.add(questions[i]);
      }
    }
    return result;
  }

  QuizState copyWith({
    List<QuizQuestion>? questions,
    int? currentIndex,
    List<int?>? answers,
    bool? isComplete,
    QuizDirection? direction,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      isComplete: isComplete ?? this.isComplete,
      direction: direction ?? this.direction,
    );
  }
}

/// 测验状态管理 Notifier
///
/// 管理一轮测验的完整状态，支持双向题目方向（enToZh / zhToEn）。
/// 使用 FamilyNotifier 接收 QuizConfig 参数。
class QuizNotifier extends FamilyNotifier<QuizState, QuizConfig> {
  @override
  QuizState build(QuizConfig config) {
    final questions = _generateQuestions(config);
    return QuizState(
      questions: questions,
      currentIndex: 0,
      answers: List<int?>.filled(questions.length, null),
      isComplete: questions.isEmpty,
      direction: config.direction,
    );
  }

  /// 生成题目列表
  List<QuizQuestion> _generateQuestions(QuizConfig config) {
    if (config.direction == QuizDirection.survival) {
      return _generateSurvivalQuestions(config);
    }

    final random = Random();
    final words = List<Word>.from(config.words)..shuffle(random);

    // 实际题目数量不超过词汇总数
    final count = min(config.questionCount, words.length);
    final selectedWords = words.take(count).toList();

    return selectedWords.map((word) {
      return _buildQuestion(word, config.words, config.direction, random);
    }).toList();
  }

  /// 生成生存降维题目列表
  List<QuizQuestion> _generateSurvivalQuestions(QuizConfig config) {
    final random = Random();
    final bank = config.survivalQuestions ?? kSurvivalQuizBank;
    final shuffled = List<SurvivalQuizQuestion>.from(bank)..shuffle(random);
    final count = min(config.questionCount, shuffled.length);

    return shuffled.take(count).map((sq) {
      // 打乱选项顺序，同时追踪正确答案
      final correctOption = sq.options[sq.correctIndex];
      final shuffledOptions = List<String>.from(sq.options)..shuffle(random);
      final newCorrectIndex = shuffledOptions.indexOf(correctOption);

      return QuizQuestion(
        options: shuffledOptions,
        correctIndex: newCorrectIndex,
        scenarioCn: sq.scenarioCn,
        explanation: sq.explanation,
      );
    }).toList();
  }

  /// 构建单道题目
  QuizQuestion _buildQuestion(
    Word word,
    List<Word> allWords,
    QuizDirection direction,
    Random random,
  ) {
    if (direction == QuizDirection.enToZh) {
      return _buildEnToZhQuestion(word, allWords, random);
    } else {
      return _buildZhToEnQuestion(word, allWords, random);
    }
  }

  /// 构建「看英文选中文」题目
  ///
  /// 题目为英文单词，选项为 4 个中文释义（1 正确 + 3 干扰，干扰项中文不重复）
  QuizQuestion _buildEnToZhQuestion(
    Word word,
    List<Word> allWords,
    Random random,
  ) {
    final correctAnswer = word.zh;

    // 从其他单词中选取干扰项（中文释义不重复）
    final distractors = _pickDistractors(
      allWords: allWords,
      excludeWord: word,
      count: 3,
      getValue: (w) => w.zh,
      excludeValue: correctAnswer,
      random: random,
    );

    // 组合选项并随机打乱
    final options = [correctAnswer, ...distractors];
    options.shuffle(random);
    final correctIndex = options.indexOf(correctAnswer);

    return QuizQuestion(
      word: word,
      options: options,
      correctIndex: correctIndex,
    );
  }

  /// 构建「看中文选英文」题目
  ///
  /// 题目为中文释义，选项为 4 个英文单词（1 正确 + 3 干扰）
  QuizQuestion _buildZhToEnQuestion(
    Word word,
    List<Word> allWords,
    Random random,
  ) {
    final correctAnswer = word.w;

    // 从其他单词中选取干扰项（英文单词不重复）
    final distractors = _pickDistractors(
      allWords: allWords,
      excludeWord: word,
      count: 3,
      getValue: (w) => w.w,
      excludeValue: correctAnswer,
      random: random,
    );

    // 组合选项并随机打乱
    final options = [correctAnswer, ...distractors];
    options.shuffle(random);
    final correctIndex = options.indexOf(correctAnswer);

    return QuizQuestion(
      word: word,
      options: options,
      correctIndex: correctIndex,
    );
  }

  /// 从词汇列表中选取干扰项
  ///
  /// [allWords] 全量词汇列表
  /// [excludeWord] 排除的正确答案单词
  /// [count] 需要的干扰项数量
  /// [getValue] 从单词中提取选项文本的函数
  /// [excludeValue] 排除的正确答案文本（避免重复）
  /// [random] 随机数生成器
  List<String> _pickDistractors({
    required List<Word> allWords,
    required Word excludeWord,
    required int count,
    required String Function(Word) getValue,
    required String excludeValue,
    required Random random,
  }) {
    // 候选干扰项：排除正确答案单词，且值不与正确答案重复
    final candidates = allWords
        .where((w) => w.w != excludeWord.w && getValue(w) != excludeValue)
        .map(getValue)
        .toSet() // 去重
        .toList();

    candidates.shuffle(random);

    // 若候选不足，降级为实际可用数量
    final actualCount = min(count, candidates.length);
    return candidates.take(actualCount).toList();
  }

  /// 记录用户答案
  ///
  /// [optionIndex] 用户选择的选项索引
  /// 记录答案但不自动跳转到下一题。
  void answer(int optionIndex) {
    if (state.isComplete) return;
    final currentIndex = state.currentIndex;
    if (currentIndex >= state.questions.length) return;
    // 已答过则不允许修改
    if (state.answers[currentIndex] != null) return;

    final newAnswers = List<int?>.from(state.answers);
    newAnswers[currentIndex] = optionIndex;
    state = state.copyWith(answers: newAnswers);
  }

  /// 切换到下一题
  ///
  /// 若当前为最后一题，则标记测验完成并更新学习进度。
  Future<void> next() async {
    if (state.isComplete) return;

    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      // 最后一题，标记完成
      state = state.copyWith(isComplete: true);
      // 更新学习进度（仅普通题型有 word）
      final wordStrings = state.questions
          .where((q) => q.word != null)
          .map((q) => q.word!.w)
          .toList();
      if (wordStrings.isNotEmpty) {
        await ref
            .read(progressNotifierProvider.notifier)
            .markStudied(wordStrings);
      }
    } else {
      state = state.copyWith(currentIndex: nextIndex);
    }
  }
}

/// Quiz Notifier FamilyNotifierProvider
final quizNotifierProvider =
    NotifierProviderFamily<QuizNotifier, QuizState, QuizConfig>(
      QuizNotifier.new,
    );
