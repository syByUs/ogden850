import 'package:flutter/material.dart';

import '../../app_theme.dart';

/// 分类筛选 Chip Widget
///
/// 显示分类名称和该分类的词汇数量。
/// 选中时使用分类对应的颜色背景，未选中时使用默认样式。
class CategoryFilterChip extends StatelessWidget {
  /// 分类标签文字（如 "全部"、"op"、"gt" 等）
  final String label;

  /// 该分类的词汇数量
  final int count;

  /// 是否处于选中状态
  final bool isSelected;

  /// 点击回调（可选）
  final VoidCallback? onTap;

  /// 分类标识符（用于获取颜色，null 表示"全部"）
  final String? category;

  const CategoryFilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.isSelected,
    this.onTap,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 获取分类颜色（"全部" 使用 onSurfaceVariant，避免 primary 黑色污染）
    final categoryColor = category != null
        ? (AppCategoryColors.foreground[category] ?? colorScheme.primary)
        : colorScheme.onSurfaceVariant;

    final categoryBgColor = category != null
        ? (AppCategoryColors.background[category] ??
              categoryColor.withValues(alpha: 0.1))
        : colorScheme.surfaceContainerHigh;

    // 选中状态的颜色
    final selectedBg = isSelected ? categoryBgColor : Colors.transparent;
    final selectedBorder = isSelected
        ? categoryColor
        : colorScheme.outlineVariant;
    final selectedTextColor = isSelected
        ? categoryColor
        : colorScheme.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selectedBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selectedBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selectedTextColor,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? categoryColor.withValues(alpha: 0.15)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected
                      ? categoryColor
                      : colorScheme.onSurfaceVariant,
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
