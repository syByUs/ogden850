import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/word.dart';

/// 词汇数据加载失败时抛出的自定义异常
class WordDataLoadException implements Exception {
  final String message;
  final Object? cause;

  const WordDataLoadException(this.message, {this.cause});

  @override
  String toString() =>
      'WordDataLoadException: $message${cause != null ? ' (cause: $cause)' : ''}';
}

/// 从 assets 加载词汇数据的数据源
///
/// 从 `assets/data/words.json` 加载并解析全量 850 词数据。
/// 解析失败的单条词条会被跳过，不影响其他词条的加载。
class AssetsWordDataSource {
  static const String _wordsAssetPath = 'assets/data/words.json';

  /// 从 assets 加载全量词汇列表
  ///
  /// 返回解析成功的 [Word] 列表。
  /// 若 assets 文件加载失败，抛出 [WordDataLoadException]。
  /// 单条词条解析失败时跳过该条，不影响整体加载。
  Future<List<Word>> loadWords() async {
    late String jsonString;

    try {
      jsonString = await rootBundle.loadString(_wordsAssetPath);
    } catch (e) {
      throw WordDataLoadException('无法加载词汇数据文件：$_wordsAssetPath', cause: e);
    }

    late List<dynamic> jsonList;
    try {
      final decoded = json.decode(jsonString);
      if (decoded is! List) {
        throw WordDataLoadException(
          '词汇数据格式错误：期望 JSON 数组，实际为 ${decoded.runtimeType}',
        );
      }
      jsonList = decoded;
    } catch (e) {
      if (e is WordDataLoadException) rethrow;
      throw WordDataLoadException('词汇数据 JSON 解析失败', cause: e);
    }

    final words = <Word>[];
    for (final item in jsonList) {
      try {
        if (item is Map<String, dynamic>) {
          words.add(Word.fromJson(item));
        }
      } catch (_) {
        // 跳过解析失败的词条，不影响其他词条加载
      }
    }

    return words;
  }
}
