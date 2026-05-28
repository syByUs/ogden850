import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_theme.dart';
import '../../domain/word.dart';
import '../../providers/srs_provider.dart';
import '../../providers/word_providers.dart';
import '../widgets/category_filter_chip.dart';
import '../widgets/word_list_tile.dart';
import 'word_detail_screen.dart';

/// 首页 — 词汇浏览
///
/// 包含：
/// - 顶部搜索栏（实时过滤）
/// - 分类筛选 Chip 行（全部 / op / gt / pt / qg / qo）
/// - 词汇列表（ListView.builder）
/// - AppBar 显示今日待复习数量
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery = '';
  String? _selectedCategory;
  final _searchController = TextEditingController();

  static const List<String> _categories = ['op', 'gt', 'pt', 'qg', 'qo'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 获取全量词汇（用于计算各分类数量和今日待复习）
    final allWordsAsync = ref.watch(allWordsProvider);

    // 构建筛选条件
    final filter = WordFilter(
      category: _selectedCategory,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );

    // 获取过滤后的词汇列表
    final filteredAsync = ref.watch(filteredWordsProvider(filter));

    // 获取今日待复习数量（监听 srsNotifierProvider 以便数据变化时刷新）
    ref.watch(srsNotifierProvider);
    final dueCount = allWordsAsync.valueOrNull != null
        ? ref
              .read(srsNotifierProvider.notifier)
              .getDueCount(allWordsAsync.valueOrNull!)
        : 0;

    return Scaffold(
      appBar: _buildAppBar(context, dueCount),
      body: Column(
        children: [
          // _buildSearchBar(context),
          allWordsAsync.when(
            data: (allWords) => _buildCategoryChips(context, allWords),
            loading: () => const SizedBox(height: 56),
            error: (e, s) => const SizedBox(height: 56),
          ),
          const Divider(height: 1),
          Expanded(
            child: filteredAsync.when(
              data: (words) => _buildWordList(context, words),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _buildErrorView(context, error),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建 AppBar（含今日待复习徽章）
  AppBar _buildAppBar(BuildContext context, int dueCount) {
    return AppBar(
      title: const Text('Basic English 850'),
      actions: [
        if (dueCount > 0)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 14,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '待复习 $dueCount',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 构建搜索栏
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: '搜索单词或中文释义...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
        ),
      ),
    );
  }

  /// 构建分类筛选 Chip 行
  Widget _buildCategoryChips(BuildContext context, List<Word> allWords) {
    // 计算各分类词汇数量
    final categoryCounts = <String, int>{};
    for (final word in allWords) {
      categoryCounts[word.c] = (categoryCounts[word.c] ?? 0) + 1;
    }

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          // "全部" Chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CategoryFilterChip(
              label: '全部',
              count: allWords.length,
              isSelected: _selectedCategory == null,
              onTap: () => setState(() => _selectedCategory = null),
            ),
          ),
          // 各分类 Chip
          ..._categories.map((cat) {
            final count = categoryCounts[cat] ?? 0;
            final catName = AppCategoryColors.names[cat] ?? cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CategoryFilterChip(
                label: catName,
                count: count,
                isSelected: _selectedCategory == cat,
                category: cat,
                onTap: () => setState(() => _selectedCategory = cat),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 构建词汇列表
  Widget _buildWordList(BuildContext context, List<Word> words) {
    if (words.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              '没有找到匹配的词汇',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: words.length,
      separatorBuilder: (context, _) =>
          const Divider(height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        final word = words[index];
        return WordListTile(
          word: word,
          onTap: () => _navigateToDetail(context, word, words),
        );
      },
    );
  }

  /// 构建错误视图
  Widget _buildErrorView(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text('加载词汇数据失败', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => ref.invalidate(allWordsProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }

  /// 跳转到单词详情页
  void _navigateToDetail(BuildContext context, Word word, List<Word> wordList) {
    final initialIndex = wordList.indexOf(word);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WordDetailScreen(
          word: word,
          wordList: wordList,
          initialIndex: initialIndex < 0 ? 0 : initialIndex,
        ),
      ),
    );
  }
}
