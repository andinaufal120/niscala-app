import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/fields.dart';
import 'property_ui_helpers.dart';

Future<void> _open(WidgetTester tester, FakePropertyRepository properties,
    FakeSubscriptionRepository subscriptions) async {
  useTallScreen(tester);
  await tester.pumpWidget(buildTestApp(
    store: InMemorySessionStore(storedSession(role: UserRole.owner)),
    properties: properties,
    subscriptions: subscriptions,
    accounts: FakeAccountRepository(),
  ));
  await tester.pumpAndSettle();
  goTo(tester, '/properti/tambah');
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester) => tester.widgetList<Text>(find.byType(Text))
    .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
    .join(' ').toLowerCase();

void main() {
  testWidgets('known quota is explained before property submission', (tester) async {
    final properties = FakePropertyRepository();
    final subscriptions = FakeSubscriptionRepository(
      subscription: makeActiveSubscription(propertyCount: 2),
      plans: [makeSubscriptionPlan(code: PlanCode.basic, maxProperties: 7)],
    );
    await _open(tester, properties, subscriptions);
    final content = _text(tester);
    expect(RegExp(r'2\s*(?:/|dari)\s*7').hasMatch(content), isTrue);
    expect(content, contains('properti'));
    expect(properties.created, isEmpty);
  });

  testWidgets(
    'disables subscription navigation while a save is pending',
    (tester) async {
      final gate = Completer<void>();
      final properties = FakePropertyRepository()..createScript.gate = gate;
      final subscriptions = FakeSubscriptionRepository(
        subscription: makeSubscription(propertyCount: 1),
        plans: [makeSubscriptionPlan(code: PlanCode.free, maxProperties: 1)],
      );
      await _open(tester, properties, subscriptions);
      await typeInto(tester, 'Nama properti (wajib)', 'Kos Baru');
      await typeInto(tester, 'Alamat (wajib)', 'Jl. Baru 5');

      final subscriptionAction = find.widgetWithText(
        TextButton,
        'Lihat Langganan',
      );
      expect(subscriptionAction, findsOneWidget);
      expect(
        tester.widget<TextButton>(subscriptionAction).onPressed,
        isNotNull,
      );

      await tapAndPump(tester, find.text('Simpan Properti'));

      expect(properties.created, hasLength(1));
      expect(subscriptionAction, findsOneWidget);
      expect(
        tester.widget<TextButton>(subscriptionAction).onPressed,
        isNull,
      );

      gate.complete();
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/properti');
      expect(find.text('Kos Baru'), findsOneWidget);
    },
  );

  testWidgets('owner at the limit is offered subscription management before saving', (tester) async {
    final properties = FakePropertyRepository();
    final subscriptions = FakeSubscriptionRepository(
      subscription: makeSubscription(propertyCount: 1),
      plans: [makeSubscriptionPlan(code: PlanCode.free, maxProperties: 1)],
    );
    await _open(tester, properties, subscriptions);
    await typeInto(tester, 'Nama properti (wajib)', 'Kos Draf');
    await typeInto(tester, 'Alamat (wajib)', 'Jl. Draf 8');
    expect(_text(tester), contains('langganan'));
    expect(properties.created, isEmpty);
    await tapVisible(tester, find.text('Lihat Langganan'));
    expect(appBarTitle('Langganan'), findsOneWidget);

    await pressBack(tester);

    expect(currentPath(tester), '/properti/tambah');
    expect(
      labeledTextField(tester, 'Nama properti (wajib)').controller!.text,
      'Kos Draf',
    );
    expect(
      labeledTextField(tester, 'Alamat (wajib)').controller!.text,
      'Jl. Draf 8',
    );
  });

  testWidgets('API quota rejection preserves the property draft through subscription and back', (tester) async {
    final properties = FakePropertyRepository()
      ..createScript.always = const ApiFailure(code: 'PROPERTY_LIMIT_REACHED');
    await _open(tester, properties, FakeSubscriptionRepository());
    await typeInto(tester, 'Nama properti (wajib)', 'Kos Draf');
    await typeInto(tester, 'Alamat (wajib)', 'Jl. Draf 8');
    await tapVisible(tester, find.text('Simpan Properti'));

    expect(properties.created, hasLength(1));
    expect(_text(tester), contains('batas'));
    await tapVisible(tester, find.text('Lihat Langganan'));
    expect(appBarTitle('Langganan'), findsOneWidget);

    await pressBack(tester);

    expect(currentPath(tester), '/properti/tambah');
    expect(
      labeledTextField(tester, 'Nama properti (wajib)').controller!.text,
      'Kos Draf',
    );
    expect(
      labeledTextField(tester, 'Alamat (wajib)').controller!.text,
      'Jl. Draf 8',
    );
    expect(find.text('Simpan Properti'), findsOneWidget);
  });

  testWidgets('unknown quota still allows a save checked by the API', (tester) async {
    final properties = FakePropertyRepository()
      ..createScript.always = const ApiFailure(code: 'PROPERTY_LIMIT_REACHED');
    final subscriptions = FakeSubscriptionRepository()
      ..subscriptionScript.always = const ApiFailure.network();
    await _open(tester, properties, subscriptions);
    await typeInto(tester, 'Nama properti (wajib)', 'Kos Baru');
    await typeInto(tester, 'Alamat (wajib)', 'Jl. Baru 5');
    await tapVisible(tester, find.text('Simpan Properti'));
    expect(properties.created, hasLength(1));
    expect(_text(tester), contains('batas'));
  });
}
