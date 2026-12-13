import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/fakes.dart';
import 'subscription_ui_helpers.dart';

String _text(WidgetTester tester) => tester.widgetList<Text>(find.byType(Text))
    .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
    .join(' ');

void main() {
  testWidgets('current plan shows used and allowed properties from API plans', (tester) async {
    final repository = FakeSubscriptionRepository(
      subscription: makeActiveSubscription(propertyCount: 2),
      plans: [makeSubscriptionPlan(code: PlanCode.basic, maxProperties: 7)],
    );
    await pumpSubscriptionApp(tester, repository);
    final content = _text(tester);
    expect(content, contains('2'));
    expect(content, contains('7'));
    expect(content.toLowerCase(), contains('properti'));
    expect(RegExp(r'2\s*(?:/|dari)\s*7').hasMatch(content), isTrue);
  });

  testWidgets('unlimited plan states usage and unlimited allowance', (tester) async {
    final repository = FakeSubscriptionRepository(
      subscription: makeActiveSubscription(planCode: PlanCode.pro, propertyCount: 5),
      plans: [makeSubscriptionPlan(code: PlanCode.pro)],
    );
    await pumpSubscriptionApp(tester, repository);
    final content = _text(tester).toLowerCase();
    expect(content, contains('5'));
    expect(content, contains('tidak terbatas'));
  });

  testWidgets('annual plan shows an explained monthly equivalent or annual saving from prices', (tester) async {
    final repository = FakeSubscriptionRepository();
    await pumpSubscriptionApp(tester, repository);
    await tap(tester, find.text('Tahunan'));
    final content = _text(tester).toLowerCase();
    expect(content, contains('490.000'));
    final roundedMonthly = content.contains('40.833') || content.contains('40.834');
    final yearlySaving = content.contains('98.000');
    expect(roundedMonthly || yearlySaving, isTrue);
    if (roundedMonthly) {
      expect(content.contains('perkiraan') || content.contains('rata-rata') || content.contains('sekitar'), isTrue);
    } else {
      expect(content.contains('hemat') || content.contains('penghematan'), isTrue);
    }
  });

  testWidgets('downgrade consequences are visible before selecting lower plan', (tester) async {
    final repository = FakeSubscriptionRepository(subscription: makeActiveSubscription(planCode: PlanCode.pro));
    await pumpSubscriptionApp(tester, repository);
    await tap(tester, find.textContaining('Lihat paket lebih rendah'));
    expect(find.text('Turunkan ke Basic'), findsOneWidget);
    final content = _text(tester).toLowerCase();
    expect(content.contains('akhir periode') || content.contains('masa aktif'), isTrue);
    expect(content.contains('hanya baca') || content.contains('tidak dapat diubah'), isTrue);
    expect(repository.scheduled, isEmpty);
  });
}
