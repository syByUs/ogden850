import 'package:flutter/material.dart';

import '../../app_theme.dart';

/// 例句高亮 Widget
///
/// 将例句中与目标单词（及其常见变形）匹配的词以分类颜色高亮显示。
/// 使用 [RichText] + [TextSpan] 实现分词与高亮渲染。
///
/// 词干匹配逻辑（大小写不敏感）：
/// - 将例句按正则 `\b\w+\b` 分词（保留标点和空格）
/// - 对每个 token 去除 -s、-es、-ed、-ing、-er、-est、-ly 后缀后与 targetWord 比较
/// - 匹配时使用 [AppTheme.categoryColors] 对应颜色 + 粗体高亮
/// - 无匹配时正常显示
class HighlightedExampleText extends StatelessWidget {
  /// 例句文本
  final String text;

  /// 目标单词（用于高亮匹配）
  final String targetWord;

  /// 单词所属分类（op/gt/pt/qg/qo），用于确定高亮颜色
  final String category;

  /// 基础文本样式（可选）
  final TextStyle? style;

  const HighlightedExampleText({
    super.key,
    required this.text,
    required this.targetWord,
    required this.category,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle =
        style ??
        Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6) ??
        const TextStyle(fontSize: 16, height: 1.6);

    final highlightColor =
        AppCategoryColors.foreground[category] ??
        Theme.of(context).colorScheme.primary;

    final spans = _buildSpans(text, targetWord, defaultStyle, highlightColor);

    return RichText(
      text: TextSpan(children: spans, style: defaultStyle),
    );
  }

  /// 将例句分词并构建 TextSpan 列表
  ///
  /// 使用正则将文本分割为「单词 token」和「非单词 token（标点/空格）」两类，
  /// 对单词 token 进行词干匹配，匹配则高亮，否则正常显示。
  static List<TextSpan> _buildSpans(
    String text,
    String targetWord,
    TextStyle baseStyle,
    Color highlightColor,
  ) {
    if (text.isEmpty) return [TextSpan(text: text)];

    final target = targetWord.toLowerCase();
    final spans = <TextSpan>[];

    // 使用正则将文本分割为 token（单词字符序列）和分隔符（非单词字符序列）
    // 例如 "He came quickly." → ["He", " ", "came", " ", "quickly", "."]
    final tokenPattern = RegExp(r'\w+|\W+');
    final matches = tokenPattern.allMatches(text);

    for (final match in matches) {
      final token = match.group(0)!;

      // 判断是否为纯单词 token（只含字母数字下划线）
      if (RegExp(r'^\w+$').hasMatch(token)) {
        if (_matchesStem(token.toLowerCase(), target)) {
          // 高亮显示
          spans.add(
            TextSpan(
              text: token,
              style: baseStyle.copyWith(
                color: highlightColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        } else {
          spans.add(TextSpan(text: token));
        }
      } else {
        // 非单词字符（标点、空格等），直接输出
        spans.add(TextSpan(text: token));
      }
    }

    return spans;
  }

  /// 词干匹配：判断 [token]（已小写）是否与 [target]（已小写）匹配
  ///
  /// 匹配规则：
  /// 1. 完全相同
  /// 2. 去除常见后缀后与 target 相同
  ///
  /// 支持的后缀（按长度从长到短依次尝试，避免过度截断）：
  /// -ing, -est, -ies, -ied, -ers, -ess
  /// -es, -ed, -er, -ly
  /// -s
  static bool _matchesStem(String token, String target) {
    if (token == target) return true;

    // 按长度从长到短尝试去除后缀
    final suffixes = [
      'ing',
      'est',
      'ies',
      'ied',
      'ers',
      'ess',
      'es',
      'ed',
      'er',
      'ly',
      's',
    ];

    for (final suffix in suffixes) {
      if (token.endsWith(suffix) && token.length > suffix.length + 1) {
        final stem = token.substring(0, token.length - suffix.length);
        if (stem == target) return true;

        // 处理双写辅音：如 running → runn → run
        if (stem.length > 1 && stem[stem.length - 1] == stem[stem.length - 2]) {
          final dedoubled = stem.substring(0, stem.length - 1);
          if (dedoubled == target) return true;
        }

        // 处理 -ies → -y：如 tries → tri → try
        if (suffix == 'ies' || suffix == 'ied') {
          final withY = '${stem}y';
          if (withY == target) return true;
        }
      }
    }

    return false;
  }
}
