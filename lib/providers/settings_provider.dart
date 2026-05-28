import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_settings.dart';
import 'word_providers.dart';

/// 设置状态管理 Notifier
///
/// 管理应用设置（TTS 语言、Flashcard 自动播放），支持持久化存储。
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final repository = ref.read(wordRepositoryProvider);
    return repository.getSettings();
  }

  /// 设置 TTS 语言
  ///
  /// [languageCode] 语言代码，如 'en-US' 或 'en-GB'
  /// 更新状态并持久化保存。
  Future<void> setTTSLanguage(String languageCode) async {
    final current = state.valueOrNull ?? const AppSettings();
    final updated = current.copyWith(ttsLanguage: languageCode);
    state = AsyncData(updated);
    final repository = ref.read(wordRepositoryProvider);
    await repository.saveSettings(updated);
  }

  /// 设置 Flashcard 自动播放发音
  ///
  /// [enabled] 是否开启自动播放
  /// 更新状态并持久化保存。
  Future<void> setFlashcardAutoPlay(bool enabled) async {
    final current = state.valueOrNull ?? const AppSettings();
    final updated = current.copyWith(flashcardAutoPlay: enabled);
    state = AsyncData(updated);
    final repository = ref.read(wordRepositoryProvider);
    await repository.saveSettings(updated);
  }

  /// 设置 TTS 语速
  ///
  /// [rate] 语速，0.1（慢）~ 1.0（快）
  /// 更新状态并持久化保存。
  Future<void> setTTSSpeechRate(double rate) async {
    final current = state.valueOrNull ?? const AppSettings();
    final updated = current.copyWith(ttsSpeechRate: rate.clamp(0.1, 1.0));
    state = AsyncData(updated);
    final repository = ref.read(wordRepositoryProvider);
    await repository.saveSettings(updated);
  }
}

/// 设置 Notifier 全局 Provider
final settingsNotifierProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
