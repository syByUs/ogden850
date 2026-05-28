import 'srs_entry.dart';

/// SRS（间隔重复系统）算法引擎
///
/// 实现简化 SM-2 算法，纯函数无状态设计。
/// 所有方法均为静态方法，不依赖任何外部状态。
///
/// 间隔规则：
/// | 掌握等级 | 下次复习间隔 |
/// |---------|------------|
/// | 0       | 1 天       |
/// | 1       | 1 天       |
/// | 2       | 3 天       |
/// | 3       | 7 天       |
/// | 4       | 14 天      |
/// | 5       | 30 天      |
class SRSEngine {
  SRSEngine._(); // 防止实例化

  /// 各掌握等级对应的复习间隔天数
  static const List<int> _intervalDays = [1, 1, 3, 7, 14, 30];

  /// 返回今日的 ISO 8601 日期字符串（如 "2024-01-15"）
  static String today() {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  /// 根据掌握等级计算下次复习日期
  ///
  /// [masteryLevel] 掌握等级（0–5），超出范围时使用最近的有效值
  /// 返回 ISO 8601 日期字符串（今日 + 对应间隔天数）
  static String computeNextReviewDate(int masteryLevel) {
    final clampedLevel = masteryLevel.clamp(0, 5);
    final days = _intervalDays[clampedLevel];
    final nextDate = DateTime.now().add(Duration(days: days));
    return nextDate.toIso8601String().substring(0, 10);
  }

  /// 处理"认识"操作，返回更新后的 SRSEntry
  ///
  /// - masteryLevel 提升 1，上限为 5
  /// - 按新等级计算 nextReviewDate
  /// - lastReviewDate 更新为今日
  /// - reviewCount 加 1
  static SRSEntry applyKnown(SRSEntry entry) {
    final newLevel = (entry.masteryLevel + 1).clamp(0, 5);
    return entry.copyWith(
      masteryLevel: newLevel,
      nextReviewDate: computeNextReviewDate(newLevel),
      lastReviewDate: today(),
      reviewCount: entry.reviewCount + 1,
    );
  }

  /// 处理"不认识"操作，返回更新后的 SRSEntry
  ///
  /// - masteryLevel 重置为 0
  /// - nextReviewDate 设为今日（立即复习）
  /// - lastReviewDate 更新为今日
  /// - reviewCount 加 1
  static SRSEntry applyUnknown(SRSEntry entry) {
    return entry.copyWith(
      masteryLevel: 0,
      nextReviewDate: today(),
      lastReviewDate: today(),
      reviewCount: entry.reviewCount + 1,
    );
  }

  /// 判断某个 SRSEntry 是否已到期（需要复习）
  ///
  /// 到期条件：nextReviewDate <= 今日
  static bool isDue(SRSEntry entry) {
    final todayStr = today();
    return entry.nextReviewDate.compareTo(todayStr) <= 0;
  }
}
