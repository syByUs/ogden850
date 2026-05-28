import '../domain/app_settings.dart';
import '../domain/progress_state.dart';
import '../domain/srs_entry.dart';
import '../domain/word.dart';
import '../domain/word_repository.dart';
import 'assets_word_data_source.dart';
import 'local_storage_data_source.dart';

/// [WordRepository] 的具体实现
///
/// 组合 [AssetsWordDataSource]（词汇数据）和 [LocalStorageDataSource]（用户数据），
/// 提供完整的数据访问层。
///
/// 对 [getAllWords] 的结果进行内存缓存，避免重复加载 assets 文件。
class WordRepositoryImpl implements WordRepository {
  final AssetsWordDataSource _assetsDataSource;
  final LocalStorageDataSource _localStorageDataSource;

  /// 全量词汇缓存，首次加载后保存在内存中
  List<Word>? _cachedWords;

  WordRepositoryImpl({
    AssetsWordDataSource? assetsDataSource,
    LocalStorageDataSource? localStorageDataSource,
  }) : _assetsDataSource = assetsDataSource ?? AssetsWordDataSource(),
       _localStorageDataSource =
           localStorageDataSource ?? LocalStorageDataSource();

  // ─── 词汇数据 ────────────────────────────────────────────────────────────────

  /// 获取全量词汇列表（850 词）
  ///
  /// 结果会被缓存在内存中，后续调用直接返回缓存，不重复加载 assets。
  /// 若加载失败，抛出 [WordDataLoadException]。
  @override
  Future<List<Word>> getAllWords() async {
    _cachedWords ??= await _assetsDataSource.loadWords();
    return _cachedWords!;
  }

  /// 按分类获取词汇列表
  ///
  /// [category] 分类标识符：op / gt / pt / qg / qo
  /// 过滤条件：[Word.c] == [category]
  @override
  Future<List<Word>> getWordsByCategory(String category) async {
    final all = await getAllWords();
    return all.where((word) => word.c == category).toList();
  }

  /// 搜索词汇
  ///
  /// [query] 搜索关键词，大小写不敏感地匹配 [Word.w]（英文单词）或 [Word.zh]（中文释义）。
  @override
  Future<List<Word>> searchWords(String query) async {
    if (query.isEmpty) return getAllWords();
    final lowerQuery = query.toLowerCase();
    final all = await getAllWords();
    return all
        .where(
          (word) =>
              word.w.toLowerCase().contains(lowerQuery) ||
              word.zh.contains(query),
        )
        .toList();
  }

  // ─── 收藏集合 ───────────────────────────────────────────────────────────────

  @override
  Future<Set<String>> getFavorites() => _localStorageDataSource.getFavorites();

  @override
  Future<void> saveFavorites(Set<String> favorites) =>
      _localStorageDataSource.saveFavorites(favorites);

  // ─── 学习进度 ───────────────────────────────────────────────────────────────

  @override
  Future<ProgressState> getProgress() => _localStorageDataSource.getProgress();

  @override
  Future<void> saveProgress(ProgressState progress) =>
      _localStorageDataSource.saveProgress(progress);

  // ─── SRS 数据 ────────────────────────────────────────────────────────────────

  @override
  Future<Map<String, SRSEntry>> getSRSData() =>
      _localStorageDataSource.getSRSData();

  @override
  Future<void> saveSRSData(Map<String, SRSEntry> data) =>
      _localStorageDataSource.saveSRSData(data);

  // ─── 应用设置 ───────────────────────────────────────────────────────────────

  @override
  Future<AppSettings> getSettings() => _localStorageDataSource.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _localStorageDataSource.saveSettings(settings);
}
