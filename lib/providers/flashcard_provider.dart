import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/word.dart';
import 'progress_provider.dart';
import 'srs_provider.dart';

/// Flashcard 配置
class FlashcardConfig {
  final List<Word> words;
  final bool srsMode; // 是否为 SRS 到期复习模式

  const FlashcardConfig({required this.words, this.srsMode = false});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlashcardConfig &&
          runtimeType == other.runtimeType &&
          srsMode == other.srsMode &&
          _listEquals(words, other.words);

  @override
  int get hashCode => Object.hash(Object.hashAll(words), srsMode);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Flashcard 状态
class FlashcardState {
  final List<Word> deck; // 待学习卡片队列（剩余）
  final List<Word> known; // 本轮已认识
  final List<Word> unknown; // 本轮不认识
  final int currentIndex; // 当前卡片在 deck 中的索引
  final bool isFlipped; // 是否已翻转
  final bool isComplete; // 本轮是否结束
  final int totalCount; // 初始牌组总数

  const FlashcardState({
    required this.deck,
    required this.known,
    required this.unknown,
    required this.currentIndex,
    required this.isFlipped,
    required this.isComplete,
    required this.totalCount,
  });

  /// 当前卡片（若 deck 非空且 currentIndex 有效）
  Word? get currentCard =>
      deck.isNotEmpty && currentIndex < deck.length ? deck[currentIndex] : null;

  FlashcardState copyWith({
    List<Word>? deck,
    List<Word>? known,
    List<Word>? unknown,
    int? currentIndex,
    bool? isFlipped,
    bool? isComplete,
    int? totalCount,
  }) {
    return FlashcardState(
      deck: deck ?? this.deck,
      known: known ?? this.known,
      unknown: unknown ?? this.unknown,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      isComplete: isComplete ?? this.isComplete,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

/// Flashcard 状态管理 Notifier
///
/// 管理一轮 Flashcard 学习的完整状态，包括牌组、翻转、认识/不认识操作。
/// 使用 FamilyNotifier 接收 FlashcardConfig 参数。
class FlashcardNotifier
    extends FamilyNotifier<FlashcardState, FlashcardConfig> {
  @override
  FlashcardState build(FlashcardConfig config) {
    // 随机打乱牌组
    final shuffled = List<Word>.from(config.words)..shuffle(Random());
    return FlashcardState(
      deck: shuffled,
      known: const [],
      unknown: const [],
      currentIndex: 0,
      isFlipped: false,
      isComplete: shuffled.isEmpty,
      totalCount: shuffled.length,
    );
  }

  /// 翻转当前卡片
  void flip() {
    if (state.isComplete) return;
    state = state.copyWith(isFlipped: !state.isFlipped);
  }

  /// 标记当前卡片为"认识"
  ///
  /// 将当前卡片加入 known 列表，调用 SRS 记录认识，移到下一张。
  /// 若所有卡片处理完毕，标记本轮结束并更新学习进度。
  Future<void> markKnown() async {
    if (state.isComplete || state.currentCard == null) return;

    final card = state.currentCard!;
    final newKnown = [...state.known, card];

    // 调用 SRS 记录认识
    await ref.read(srsNotifierProvider.notifier).recordKnown(card.w);

    // 移除当前卡片，移到下一张
    final newDeck = List<Word>.from(state.deck)..removeAt(state.currentIndex);
    final isComplete = newDeck.isEmpty;

    state = state.copyWith(
      deck: newDeck,
      known: newKnown,
      currentIndex: 0, // 移除后始终从索引 0 开始
      isFlipped: false,
      isComplete: isComplete,
    );

    // 本轮结束时更新学习进度
    if (isComplete) {
      await _markProgress([...newKnown, ...state.unknown]);
    }
  }

  /// 标记当前卡片为"不认识"
  ///
  /// 将当前卡片加入 unknown 列表，调用 SRS 记录不认识，移到下一张。
  /// 若所有卡片处理完毕，标记本轮结束并更新学习进度。
  Future<void> markUnknown() async {
    if (state.isComplete || state.currentCard == null) return;

    final card = state.currentCard!;
    final newUnknown = [...state.unknown, card];

    // 调用 SRS 记录不认识
    await ref.read(srsNotifierProvider.notifier).recordUnknown(card.w);

    // 移除当前卡片，移到下一张
    final newDeck = List<Word>.from(state.deck)..removeAt(state.currentIndex);
    final isComplete = newDeck.isEmpty;

    state = state.copyWith(
      deck: newDeck,
      unknown: newUnknown,
      currentIndex: 0, // 移除后始终从索引 0 开始
      isFlipped: false,
      isComplete: isComplete,
    );

    // 本轮结束时更新学习进度
    if (isComplete) {
      await _markProgress([...state.known, ...newUnknown]);
    }
  }

  /// 更新学习进度
  Future<void> _markProgress(List<Word> allWords) async {
    final wordStrings = allWords.map((w) => w.w).toList();
    await ref.read(progressNotifierProvider.notifier).markStudied(wordStrings);
  }
}

/// Flashcard Notifier FamilyNotifierProvider
final flashcardNotifierProvider =
    NotifierProviderFamily<FlashcardNotifier, FlashcardState, FlashcardConfig>(
      FlashcardNotifier.new,
    );
