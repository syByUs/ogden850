/// 应用设置数据模型
///
/// 保存用户的个性化设置，持久化存储于 SharedPreferences。
class AppSettings {
  final String ttsLanguage; // TTS 语言代码，'en-US' 或 'en-GB'，默认 'en-US'
  final bool flashcardAutoPlay; // Flashcard 自动播放发音，默认 false

  const AppSettings({
    this.ttsLanguage = 'en-US',
    this.flashcardAutoPlay = false,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    ttsLanguage: json['ttsLanguage'] as String? ?? 'en-US',
    flashcardAutoPlay: json['flashcardAutoPlay'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'ttsLanguage': ttsLanguage,
    'flashcardAutoPlay': flashcardAutoPlay,
  };

  AppSettings copyWith({String? ttsLanguage, bool? flashcardAutoPlay}) =>
      AppSettings(
        ttsLanguage: ttsLanguage ?? this.ttsLanguage,
        flashcardAutoPlay: flashcardAutoPlay ?? this.flashcardAutoPlay,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          ttsLanguage == other.ttsLanguage &&
          flashcardAutoPlay == other.flashcardAutoPlay;

  @override
  int get hashCode => Object.hash(ttsLanguage, flashcardAutoPlay);

  @override
  String toString() =>
      'AppSettings(ttsLanguage: $ttsLanguage, flashcardAutoPlay: $flashcardAutoPlay)';
}
