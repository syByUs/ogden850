import 'app_settings.dart';
import 'progress_state.dart';
import 'srs_entry.dart';
import 'word.dart';

/// 词汇数据仓库抽象接口
///
/// 定义所有数据访问操作，由具体实现类（如 WordRepositoryImpl）提供实现。
/// 上层 Provider 和 Use Case 只依赖此接口，不依赖具体实现。
abstract class WordRepository {
  /// 获取全量词汇列表（850 词）
  Future<List<Word>> getAllWords();

  /// 按分类获取词汇列表
  ///
  /// [category] 分类标识符：op / gt / pt / qg / qo
  Future<List<Word>> getWordsByCategory(String category);

  /// 搜索词汇
  ///
  /// [query] 搜索关键词，匹配单词（w）或中文释义（zh），大小写不敏感
  Future<List<Word>> searchWords(String query);

  /// 获取收藏单词集合（单词字符串集合）
  Future<Set<String>> getFavorites();

  /// 保存收藏单词集合
  Future<void> saveFavorites(Set<String> favorites);

  /// 获取学习进度状态
  Future<ProgressState> getProgress();

  /// 保存学习进度状态
  Future<void> saveProgress(ProgressState progress);

  /// 获取所有单词的 SRS 数据
  ///
  /// 返回以单词字符串为键的 SRSEntry 映射
  Future<Map<String, SRSEntry>> getSRSData();

  /// 保存所有单词的 SRS 数据
  Future<void> saveSRSData(Map<String, SRSEntry> data);

  /// 获取应用设置
  Future<AppSettings> getSettings();

  /// 保存应用设置
  Future<void> saveSettings(AppSettings settings);
}
