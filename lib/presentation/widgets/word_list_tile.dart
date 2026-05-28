import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';

/// 词汇列表单条 Widget
///
/// 显示单词的核心信息：英文单词（粗体）、分类彩色标签、中文释义（截断）。
/// 点击时触发 [onTap] 回调。
class WordListTile extends StatelessWidget {
  /// 要显示的单词数据
  final Word word;

  /// 点击回调（可选）
  final VoidCallback? onTap;

  const WordListTile({super.key, required this.word, this.onTap});

  @override
  Widget build(BuildContext context) {
    final categoryColor =
        AppCategoryColors.foreground[word.c] ??
        Theme.of(context).colorScheme.primary;
    final categoryBgColor =
        AppCategoryColors.background[word.c] ??
        categoryColor.withValues(alpha: 0.1);
    final categoryName = AppCategoryColors.names[word.c] ?? word.c;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 左侧：单词 + 分类标签
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 单词（粗体）
                  Text(
                    word.w,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // 中文释义（截断）
                  Text(
                    word.zh,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // 右侧：分类标签 Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: categoryBgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: categoryColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                categoryName,
                style: TextStyle(
                  color: categoryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
