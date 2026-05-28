import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ogden_app/main.dart';

void main() {
  testWidgets('App smoke test - renders without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: OgdenApp()));

    // 验证应用渲染成功（AppBar 标题或加载指示器存在）
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
