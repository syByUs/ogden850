import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'domain/word.dart';
import 'presentation/screens/favorites_screen.dart';
import 'presentation/screens/flashcard_screen.dart';
import 'presentation/screens/golden_words_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/initial_assessment_screen.dart';
import 'presentation/screens/progress_screen.dart';
import 'presentation/screens/quiz_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/screens/word_detail_screen.dart';
import 'providers/assessment_provider.dart';
import 'providers/flashcard_provider.dart';

// ── 路由路径常量 ──────────────────────────────────────────────────

class AppRoutes {
  static const assessment = '/assessment';
  static const shell = '/shell';
  static const home = '/shell/home';
  static const favorites = '/shell/favorites';
  static const progress = '/shell/progress';
  static const settings = '/shell/settings';
  static const wordDetail = '/word';
  static const flashcard = '/flashcard';
  static const quiz = '/quiz';
  static const goldenWords = '/golden-words';
}

// ── Extra 数据类型 ────────────────────────────────────────────────

class WordDetailExtra {
  final Word word;
  final List<Word> wordList;
  final int initialIndex;

  const WordDetailExtra({
    required this.word,
    required this.wordList,
    this.initialIndex = 0,
  });
}

class QuizExtra {
  final List<Word> words;

  const QuizExtra({required this.words});
}

// ── Router Provider ───────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  final assessmentNotifier = ValueNotifier<bool?>(null);

  // 监听评估状态变化，触发路由刷新
  ref.listen<AsyncValue<AssessmentState>>(assessmentProvider, (_, next) {
    assessmentNotifier.value = next.valueOrNull?.isCompleted;
  });

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: assessmentNotifier,
    redirect: (context, state) {
      final assessAsync = ref.read(assessmentProvider);

      // 评估状态加载中，不重定向
      if (assessAsync.isLoading) return null;

      final isCompleted = assessAsync.valueOrNull?.isCompleted ?? true;
      final isOnAssessment = state.matchedLocation == AppRoutes.assessment;

      if (!isCompleted && !isOnAssessment) {
        return AppRoutes.assessment;
      }
      if (isCompleted && isOnAssessment) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      // ── 冷启动评估 ──────────────────────────────────────────
      GoRoute(
        path: AppRoutes.assessment,
        builder: (context, state) => const InitialAssessmentScreen(),
      ),

      // ── 主框架（底部导航 Shell）──────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // ── 单词详情 ─────────────────────────────────────────────
      GoRoute(
        path: '${AppRoutes.wordDetail}/:word',
        builder: (context, state) {
          final extra = state.extra as WordDetailExtra?;
          if (extra != null) {
            return WordDetailScreen(
              word: extra.word,
              wordList: extra.wordList,
              initialIndex: extra.initialIndex,
            );
          }
          // fallback：仅有路径参数时，构造单词列表为空
          return WordDetailScreen(
            word: Word(
              w: state.pathParameters['word'] ?? '',
              c: 'op',
              zh: '',
              en: '',
              ex: '',
              exz: '',
              s: [],
            ),
            wordList: const [],
          );
        },
      ),

      // ── Flashcard ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.flashcard,
        builder: (context, state) {
          final config = state.extra as FlashcardConfig?;
          if (config == null) return const SizedBox.shrink();
          return FlashcardScreen(config: config);
        },
      ),

      // ── Quiz ─────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.quiz,
        builder: (context, state) {
          final extra = state.extra as QuizExtra?;
          if (extra == null) return const SizedBox.shrink();
          return QuizScreen(words: extra.words);
        },
      ),

      // ── 黄金18词实验室 ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.goldenWords,
        builder: (context, state) => const GoldenWordsScreen(),
      ),
    ],
  );
});

// ── AppShell（底部导航）──────────────────────────────────────────

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: '收藏',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: '进度',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '设置',
          ),
        ],
      ),
    );
  }
}
