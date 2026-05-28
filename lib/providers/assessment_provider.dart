import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/srs_engine.dart';
import '../domain/srs_entry.dart';
import '../domain/word.dart';
import 'srs_provider.dart';

const _kAssessmentCompletedKey = 'assessment_completed';
const _kSrsDataKey = 'srs_data';

/// 冷启动评估状态
class AssessmentState {
  final bool isCompleted;
  final List<Word> sampleWords;
  final Set<String> knownWords;
  final int currentIndex;
  final bool isSettling;

  const AssessmentState({
    required this.isCompleted,
    this.sampleWords = const [],
    this.knownWords = const {},
    this.currentIndex = 0,
    this.isSettling = false,
  });

  bool get isAllDone => currentIndex >= sampleWords.length;

  AssessmentState copyWith({
    bool? isCompleted,
    List<Word>? sampleWords,
    Set<String>? knownWords,
    int? currentIndex,
    bool? isSettling,
  }) => AssessmentState(
    isCompleted: isCompleted ?? this.isCompleted,
    sampleWords: sampleWords ?? this.sampleWords,
    knownWords: knownWords ?? this.knownWords,
    currentIndex: currentIndex ?? this.currentIndex,
    isSettling: isSettling ?? this.isSettling,
  );
}

/// 冷启动评估状态管理 Notifier
class AssessmentNotifier extends AsyncNotifier<AssessmentState> {
  @override
  Future<AssessmentState> build() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_kAssessmentCompletedKey) ?? false;
    return AssessmentState(isCompleted: completed);
  }

  /// 初始化评估样本，从全量词汇中随机抽取 20 个单词
  void initSample(List<Word> allWords) {
    final current = state.valueOrNull;
    if (current == null || current.isCompleted) return;
    if (current.sampleWords.isNotEmpty) return; // 已初始化，不重复抽样

    final shuffled = List<Word>.from(allWords)..shuffle(Random());
    final sample = shuffled.take(20).toList();

    state = AsyncData(current.copyWith(sampleWords: sample, currentIndex: 0));
  }

  /// 右滑：记录为"认识"，推进到下一张卡片
  void swipeRight(String word) {
    final current = state.valueOrNull;
    if (current == null) return;

    final newKnown = Set<String>.from(current.knownWords)..add(word);
    final nextIndex = current.currentIndex + 1;
    final isSettling = nextIndex >= current.sampleWords.length;

    state = AsyncData(
      current.copyWith(
        knownWords: newKnown,
        currentIndex: nextIndex,
        isSettling: isSettling,
      ),
    );
  }

  /// 左滑：不认识，推进到下一张卡片
  void swipeLeft() {
    final current = state.valueOrNull;
    if (current == null) return;

    final nextIndex = current.currentIndex + 1;
    final isSettling = nextIndex >= current.sampleWords.length;

    state = AsyncData(
      current.copyWith(currentIndex: nextIndex, isSettling: isSettling),
    );
  }

  /// 完成评估：批量写入 SRS，持久化完成标记
  Future<void> completeAssessment() async {
    final current = state.valueOrNull;
    if (current == null) return;

    // 批量初始化认识单词的 SRS 记录（masteryLevel = 1）
    if (current.knownWords.isNotEmpty) {
      final srsData = ref.read(srsNotifierProvider).valueOrNull ?? {};
      final newData = Map<String, SRSEntry>.from(srsData);

      for (final word in current.knownWords) {
        final existing = newData[word];
        if (existing == null || existing.masteryLevel == 0) {
          newData[word] = SRSEntry(
            word: word,
            masteryLevel: 1,
            reviewCount: 1,
            lastReviewDate: SRSEngine.today(),
            nextReviewDate: SRSEngine.computeNextReviewDate(1),
          );
        }
      }

      // 更新 SRS provider 内存状态
      ref.read(srsNotifierProvider.notifier).state = AsyncData(newData);

      // 持久化 SRS 数据
      try {
        final prefs = await SharedPreferences.getInstance();
        final map = newData.map((k, v) => MapEntry(k, v.toJson()));
        await prefs.setString(_kSrsDataKey, jsonEncode(map));
      } catch (_) {
        // 静默处理写入失败
      }
    }

    // 写入评估完成标记
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kAssessmentCompletedKey, true);
    } catch (_) {
      // 静默处理
    }

    state = AsyncData(current.copyWith(isCompleted: true));
  }

  /// 跳过评估（数据加载失败时的降级路径）
  Future<void> skipAssessment() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kAssessmentCompletedKey, true);
    } catch (_) {
      // 静默处理
    }
    final current =
        state.valueOrNull ?? const AssessmentState(isCompleted: false);
    state = AsyncData(current.copyWith(isCompleted: true));
  }

  /// 计算掌握基数：右滑数量 × 15，最大值 850
  static int computeMasteryBase(int knownCount) {
    return min(knownCount * 15, 850);
  }
}

/// 评估状态全局 Provider
final assessmentProvider =
    AsyncNotifierProvider<AssessmentNotifier, AssessmentState>(
      AssessmentNotifier.new,
    );
