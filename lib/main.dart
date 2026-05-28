import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';
import 'presentation/screens/favorites_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/initial_assessment_screen.dart';
import 'presentation/screens/progress_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'providers/assessment_provider.dart';

void main() {
  runApp(const ProviderScope(child: OgdenApp()));
}

class OgdenApp extends StatelessWidget {
  const OgdenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Ogden's Basic English",
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const _AppRoot(),
    );
  }
}

/// 应用根节点：根据评估完成状态决定显示评估界面还是主界面
class _AppRoot extends ConsumerWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assessAsync = ref.watch(assessmentProvider);

    return assessAsync.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.paperCream,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const AppShell(), // 加载失败直接进主界面
      data: (state) {
        if (!state.isCompleted) {
          return const InitialAssessmentScreen();
        }
        return const AppShell();
      },
    );
  }
}

/// 应用主框架：底部 tab 导航 + IndexedStack 保持各页面状态
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _pages = [
    HomeScreen(),
    FavoritesScreen(),
    ProgressScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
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
