import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'settings_provider.dart';

/// TTS 播放状态
class TTSState {
  final bool isPlaying;
  final bool isAvailable;
  final String? currentWord;

  const TTSState({
    this.isPlaying = false,
    this.isAvailable = false,
    this.currentWord,
  });

  TTSState copyWith({
    bool? isPlaying,
    bool? isAvailable,
    String? currentWord,
    bool clearCurrentWord = false,
  }) {
    return TTSState(
      isPlaying: isPlaying ?? this.isPlaying,
      isAvailable: isAvailable ?? this.isAvailable,
      currentWord: clearCurrentWord ? null : (currentWord ?? this.currentWord),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TTSState &&
          runtimeType == other.runtimeType &&
          isPlaying == other.isPlaying &&
          isAvailable == other.isAvailable &&
          currentWord == other.currentWord;

  @override
  int get hashCode => Object.hash(isPlaying, isAvailable, currentWord);

  @override
  String toString() =>
      'TTSState(isPlaying: $isPlaying, isAvailable: $isAvailable, currentWord: $currentWord)';
}

/// TTS 状态管理 Notifier
///
/// 管理 FlutterTts 实例的生命周期和播放状态。
/// TTS 不可用时所有操作静默失败，不影响其他功能。
class TTSNotifier extends Notifier<TTSState> {
  FlutterTts? _tts;

  @override
  TTSState build() {
    _initTTS();
    // 监听设置变化，同步语速和语言
    ref.listen(settingsNotifierProvider, (prev, next) {
      final settings = next.valueOrNull;
      if (settings == null || _tts == null || !state.isAvailable) return;
      final prevSettings = prev?.valueOrNull;
      if (prevSettings?.ttsSpeechRate != settings.ttsSpeechRate) {
        _tts!.setSpeechRate(settings.ttsSpeechRate);
      }
      if (prevSettings?.ttsLanguage != settings.ttsLanguage) {
        _tts!.setLanguage(settings.ttsLanguage);
      }
    });
    // 在 Provider 销毁时停止 TTS
    ref.onDispose(() {
      _tts?.stop();
    });
    return const TTSState(isPlaying: false, isAvailable: false);
  }

  /// 初始化 FlutterTts 实例
  ///
  /// 设置语速、语言，检测可用性。
  /// 初始化失败时将 isAvailable 置为 false，不抛出异常。
  Future<void> _initTTS() async {
    try {
      _tts = FlutterTts();
      // 读取已保存的语速，默认 0.5
      final settings = ref.read(settingsNotifierProvider).valueOrNull;
      await _tts!.setSpeechRate(settings?.ttsSpeechRate ?? 0.5);
      await _tts!.setLanguage(settings?.ttsLanguage ?? 'en-US');

      // 设置播放完成回调，重置 isPlaying 状态
      _tts!.setCompletionHandler(() {
        state = state.copyWith(isPlaying: false, clearCurrentWord: true);
      });

      // 设置错误回调，重置 isPlaying 状态
      _tts!.setErrorHandler((message) {
        state = state.copyWith(isPlaying: false, clearCurrentWord: true);
      });

      // 检测 TTS 可用性
      final isAvailable = await _checkAvailability();
      state = state.copyWith(isAvailable: isAvailable);
    } catch (_) {
      // 初始化失败，TTS 不可用
      _tts = null;
      state = state.copyWith(isAvailable: false);
    }
  }

  /// 检测 TTS 是否可用
  Future<bool> _checkAvailability() async {
    try {
      final result = await _tts!.isLanguageAvailable('en-US');
      // flutter_tts 返回值可能是 bool 或 int（1 表示可用）
      if (result is bool) return result;
      if (result is int) return result == 1;
      return true; // 默认认为可用
    } catch (_) {
      return true; // 检测失败时默认认为可用，避免误判
    }
  }

  /// 播放单词发音
  ///
  /// [word] 要播放的单词
  /// TTS 不可用时静默失败。
  Future<void> speak(String word) async {
    if (_tts == null || !state.isAvailable) return;
    try {
      await _tts!.stop(); // 停止当前播放
      state = state.copyWith(isPlaying: true, currentWord: word);
      await _tts!.speak(word);
    } catch (_) {
      // 播放失败，重置状态
      state = state.copyWith(isPlaying: false, clearCurrentWord: true);
    }
  }

  /// 停止播放
  ///
  /// TTS 不可用时静默失败。
  Future<void> stop() async {
    if (_tts == null || !state.isAvailable) return;
    try {
      await _tts!.stop();
      state = state.copyWith(isPlaying: false, clearCurrentWord: true);
    } catch (_) {
      state = state.copyWith(isPlaying: false, clearCurrentWord: true);
    }
  }

  /// 切换 TTS 语言
  ///
  /// [code] 语言代码，如 'en-US' 或 'en-GB'
  /// TTS 不可用时静默失败。
  Future<void> setLanguage(String code) async {
    if (_tts == null || !state.isAvailable) return;
    try {
      await _tts!.setLanguage(code);
    } catch (_) {
      // 语言切换失败，静默处理
    }
  }
}

/// TTS Notifier 全局 Provider
final ttsNotifierProvider = NotifierProvider<TTSNotifier, TTSState>(
  TTSNotifier.new,
);
