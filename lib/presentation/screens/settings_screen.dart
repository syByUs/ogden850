import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/settings_provider.dart';

/// 设置页面
///
/// 提供：
/// - TTS 语言切换（en-US / en-GB，RadioListTile）
/// - Flashcard 自动播放发音开关（SwitchListTile）
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: settingsAsync.when(
        data: (settings) => ListView(
          children: [
            // ── TTS 语言 ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text(
                '发音语言',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            RadioGroup<String>(
              groupValue: settings.ttsLanguage,
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(settingsNotifierProvider.notifier)
                      .setTTSLanguage(value);
                }
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('美式英语'),
                    subtitle: const Text('en-US'),
                    value: 'en-US',
                  ),
                  RadioListTile<String>(
                    title: const Text('英式英语'),
                    subtitle: const Text('en-GB'),
                    value: 'en-GB',
                  ),
                ],
              ),
            ),
            const Divider(),
            // ── Flashcard 设置 ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Flashcard',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('自动播放发音'),
              subtitle: const Text('翻到 Flashcard 正面时自动朗读单词'),
              value: settings.flashcardAutoPlay,
              onChanged: (value) {
                ref
                    .read(settingsNotifierProvider.notifier)
                    .setFlashcardAutoPlay(value);
              },
            ),
            const Divider(),
            // ── 关于 ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                '关于',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("Ogden's Basic English"),
              subtitle: const Text('基于 850 核心词汇的英语学习应用'),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载设置失败：$e')),
      ),
    );
  }
}
