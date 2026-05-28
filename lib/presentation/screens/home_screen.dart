import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_theme.dart';
import '../../domain/srs_entry.dart';
import '../../domain/word.dart';
import '../../providers/srs_provider.dart';
import '../../providers/word_providers.dart';
import '../../router.dart';
import '../widgets/category_filter_chip.dart';
import '../widgets/progress_dot_matrix.dart';
import '../widgets/word_list_tile.dart';

/// 首页 — 词汇浏览（重塑版）
///
/// 包含：
/// - 进度点阵墙（25×34，850 个格子）
/// - 黄金18词核心实验室 Banner
/// - 分类筛选 Chip 行
/// - 词汇列表（CustomScrollView + SliverList）
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery = '';
  String? _selectedCategory;
  bool _isSearching = false;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  static const List<String> _categories = ['op', 'gt', 'pt', 'qg', 'qo'];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _isSearching = true);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _searchFocusNode.requestFocus(),
    );
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final allWordsAsync = ref.watch(allWordsProvider);
    final srsAsync = ref.watch(srsNotifierProvider);

    final filter = WordFilter(
      category: _selectedCategory,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );
    final filteredAsync = ref.watch(filteredWordsProvider(filter));

    final dueCount = allWordsAsync.valueOrNull != null
        ? ref
              .read(srsNotifierProvider.notifier)
              .getDueCount(allWordsAsync.valueOrNull!)
        : 0;

    // 已掌握数量（masteryLevel >= 1）
    final masteredCount =
        srsAsync.valueOrNull?.values.where((e) => e.masteryLevel >= 1).length ??
        0;

    return Scaffold(
      appBar: _buildAppBar(context, dueCount),
      body: filteredAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildErrorView(context, error),
        data: (filteredWords) {
          final isFiltering =
              _selectedCategory != null || _searchQuery.isNotEmpty;

          return CustomScrollView(
            slivers: [
              // ── 进度点阵墙（仅无筛选时显示）────────────────
              if (!isFiltering)
                SliverToBoxAdapter(
                  child: allWordsAsync.when(
                    data: (allWords) => _buildDotMatrixSection(
                      context,
                      allWords,
                      srsAsync.valueOrNull ?? {},
                      masteredCount,
                    ),
                    loading: () => const SizedBox(height: 8),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ),

              // ── 黄金18词 Banner（仅无筛选时显示）───────────
              if (!isFiltering)
                SliverToBoxAdapter(child: _buildGoldenWordsBanner(context)),

              // ── 分类筛选 Chip 行 ─────────────────────────────
              SliverToBoxAdapter(
                child: allWordsAsync.when(
                  data: (allWords) => _buildCategoryChips(context, allWords),
                  loading: () => const SizedBox(height: 52),
                  error: (_, __) => const SizedBox(height: 52),
                ),
              ),

              SliverToBoxAdapter(child: const Divider(height: 1)),

              // ── 词汇列表 ─────────────────────────────────────
              if (filteredWords.isEmpty)
                SliverFillRemaining(child: _buildEmptyView(context))
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index < filteredWords.length - 1) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WordListTile(
                            word: filteredWords[index],
                            onTap: () => _navigateToDetail(
                              context,
                              filteredWords[index],
                              filteredWords,
                            ),
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                        ],
                      );
                    }
                    return WordListTile(
                      word: filteredWords[index],
                      onTap: () => _navigateToDetail(
                        context,
                        filteredWords[index],
                        filteredWords,
                      ),
                    );
                  }, childCount: filteredWords.length),
                ),
            ],
          );
        },
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────

  AppBar _buildAppBar(BuildContext context, int dueCount) {
    if (_isSearching) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _closeSearch,
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: '搜索单词或中文释义...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
          ),
          style: Theme.of(context).textTheme.bodyLarge,
          autofocus: true,
        ),
      );
    }

    return AppBar(
      title: const Text('Basic English 850'),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: '搜索',
          onPressed: _openSearch,
        ),
        if (dueCount > 0)
          Padding(
            padding: const EdgeInsets.only(right: 12),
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

  // ── 进度点阵墙区域 ────────────────────────────────────────────

  Widget _buildDotMatrixSection(
    BuildContext context,
    List<Word> allWords,
    Map<String, SRSEntry> srsData,
    int masteredCount,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 统计文字
          Row(
            children: [
              Text(
                '已掌握 ',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                '$masteredCount',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.stoneBlack,
                ),
              ),
              Text(
                ' / 850',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              // 图例
              _buildLegendDot(AppColors.surfaceContainerHighest, '未学'),
              const SizedBox(width: 8),
              _buildLegendDot(
                AppColors.forestGreen.withValues(alpha: 0.7),
                '已学',
              ),
              const SizedBox(width: 8),
              _buildLegendDot(AppColors.harvestGold, '精通'),
            ],
          ),
          const SizedBox(height: 12),
          // 点阵墙（居中）
          Center(
            child: ProgressDotMatrix(words: allWords, srsData: srsData),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // ── 黄金18词 Banner ───────────────────────────────────────────

  Widget _buildGoldenWordsBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: InkWell(
        onTap: () => context.push(AppRoutes.goldenWords),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.stoneBlack,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Text('⚡', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '黄金18词核心实验室',
                      style: TextStyle(
                        color: AppColors.harvestGold,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Georgia',
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '掌握词块搭配，用小词说大话',
                      style: TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── 分类筛选 Chip 行 ──────────────────────────────────────────

  Widget _buildCategoryChips(BuildContext context, List<Word> allWords) {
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
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CategoryFilterChip(
              label: '全部',
              count: allWords.length,
              isSelected: _selectedCategory == null,
              onTap: () => setState(() => _selectedCategory = null),
            ),
          ),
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

  // ── 空状态 ────────────────────────────────────────────────────

  Widget _buildEmptyView(BuildContext context) {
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

  // ── 错误视图 ──────────────────────────────────────────────────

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

  // ── 导航 ──────────────────────────────────────────────────────

  void _navigateToDetail(BuildContext context, Word word, List<Word> wordList) {
    final initialIndex = wordList.indexOf(word);
    context.push(
      '${AppRoutes.wordDetail}/${word.w}',
      extra: WordDetailExtra(
        word: word,
        wordList: wordList,
        initialIndex: initialIndex < 0 ? 0 : initialIndex,
      ),
    );
  }
}
