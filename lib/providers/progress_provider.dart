import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/progress_state.dart';
import 'word_providers.dart';

/// 学习进度 Notifier
///
/// 管理用户的学习进度，包括已学习单词集合和连续学习天数（Streak）。
class ProgressNotifier extends AsyncNotifier<ProgressState> {
  @override
  Future<ProgressState> build() async {
    final repository = ref.watch(wordRepositoryProvider);
    return repository.getProgress();
  }

  /// 将 [words] 标记为已学习
  ///
  /// 将单词加入 studiedWords 集合，更新 Streak，并持久化到本地存储。
  Future<void> markStudied(List<String> words) async {
    final current = state.valueOrNull ?? ProgressState.initial();
    final updatedStudied = Set<String>.from(current.studiedWords)
      ..addAll(words);

    // 先更新 studiedWords，再计算 streak
    var updated = current.copyWith(studiedWords: updatedStudied);
    updated = _computeStreak(updated);

    state = AsyncValue.data(updated);

    final repository = ref.read(wordRepositoryProvider);
    await repository.saveProgress(updated);
  }

  /// 计算并更新 Streak（内部方法）
  ///
  /// - lastStudyDate 为 null 或与今日相差 > 1 天：streakDays = 1（今日开始新 streak）
  /// - lastStudyDate 与今日相差恰好 1 天：streakDays += 1
  /// - lastStudyDate == 今日：不变（当日已记录）
  /// - 更新 lastStudyDate = 今日
  ProgressState _computeStreak(ProgressState current) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = current.lastStudyDate;

    int newStreakDays;

    if (lastDate == null) {
      // 首次学习，开始新 streak
      newStreakDays = 1;
    } else if (lastDate == today) {
      // 当日已记录，不变
      newStreakDays = current.streakDays;
    } else {
      final last = DateTime.parse(lastDate);
      final todayDate = DateTime.parse(today);
      final diff = todayDate.difference(last).inDays;

      if (diff == 1) {
        // 连续学习，streak +1
        newStreakDays = current.streakDays + 1;
      } else {
        // 相差 > 1 天，重置 streak 为 1（今日开始新 streak）
        newStreakDays = 1;
      }
    }

    return current.copyWith(streakDays: newStreakDays, lastStudyDate: today);
  }

  /// 更新 Streak（公开方法，供外部调用）
  ///
  /// 直接对当前状态执行 streak 计算并持久化。
  Future<void> updateStreak() async {
    final current = state.valueOrNull ?? ProgressState.initial();
    final updated = _computeStreak(current);

    state = AsyncValue.data(updated);

    final repository = ref.read(wordRepositoryProvider);
    await repository.saveProgress(updated);
  }
}

/// 学习进度 Provider
final progressNotifierProvider =
    AsyncNotifierProvider<ProgressNotifier, ProgressState>(
      ProgressNotifier.new,
    );
