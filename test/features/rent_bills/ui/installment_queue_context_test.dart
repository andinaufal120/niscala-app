import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala/features/rent_bills/ui/installment_request_queue_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';

const _firstBill = '6b6f1566-02bc-4d11-8ef7-cb4b4563c5a3';
const _secondBill = '2fdb2e17-0606-47b4-ae25-d4ad2c81b645';
const _firstRequest = 'e70bd79d-936c-451c-8ad9-da47fb4b03cc';
const _secondRequest = 'b9cbfdbf-692b-45a8-bfef-6ae5d75170c6';

Map<String, Object> _proposal({
  required String billId,
  required String requestId,
  Map<String, String>? context,
}) => {
  'id': requestId,
  'rentBillId': billId,
  'status': 'pending',
  'version': 1,
  'installments': [
    {'amount': 400000, 'dueDate': '2026-12-05'},
    {'amount': 600000, 'dueDate': '2026-12-20'},
  ],
  'revisions': [],
  'canDecide': true,
  'context': ?context,
};

Future<void> _open(
  WidgetTester tester,
  List<Map<String, Object>> proposals,
) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const InstallmentRequestQueueScreen(),
      ),
      GoRoute(
        path: '/pembayaran/tagihan/:billId',
        builder: (_, state) => Scaffold(
          body: Text(
            '${state.pathParameters['billId']}|'
            '${state.uri.queryParameters['cicilan']}',
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final response = InstallmentRequestList.fromJson({
    'canSubmit': false,
    'items': proposals,
  })!;
  await pumpAtLargeText(
    tester,
    ProviderScope(
      overrides: [
        pendingInstallmentRequestsProvider.overrideWith((_) async => response),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _textContaining(String value) =>
    find.textContaining(value, findRichText: true);

Finder _requestCard(String tenant) =>
    find.ancestor(of: _textContaining(tenant), matching: find.byType(Card));

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  testWidgets('two identical schedules show their distinct bill context', (
    tester,
  ) async {
    await _open(tester, [
      _proposal(
        billId: _firstBill,
        requestId: _firstRequest,
        context: {
          'tenantName': 'Dewi Larasati',
          'roomNumber': 'A12',
          'propertyName': 'Kos Melati',
        },
      ),
      _proposal(
        billId: _secondBill,
        requestId: _secondRequest,
        context: {
          'tenantName': 'Budi Santoso',
          'roomNumber': 'B17',
          'propertyName': 'Kos Kenanga',
        },
      ),
    ]);

    for (final (tenant, room, property) in [
      ('Dewi Larasati', 'A12', 'Kos Melati'),
      ('Budi Santoso', 'B17', 'Kos Kenanga'),
    ]) {
      final card = _requestCard(tenant);
      await tester.scrollUntilVisible(
        card,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(card);
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: _textContaining(room)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: _textContaining(property)),
        findsOneWidget,
      );
      final handle = tester.ensureSemantics();
      try {
        final label = tester.getSemantics(_textContaining(tenant)).label;
        expect(label, contains(tenant));
        expect(label, contains(room));
        expect(label, contains(property));
      } finally {
        handle.dispose();
      }
    }
    await expectMeetsA11yGuidelines(tester);

    final title = _textContaining('Budi Santoso');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    expect(title.hitTestable(), findsOneWidget);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('$_secondBill|1'), findsOneWidget);
  });

  testWidgets('an older response without context keeps the schedule usable', (
    tester,
  ) async {
    await _open(tester, [
      _proposal(billId: _firstBill, requestId: _firstRequest),
    ]);

    expect(_textContaining('2 cicilan'), findsOneWidget);
    expect(_textContaining('Rp1.000.000'), findsOneWidget);
    expect(_textContaining('5 Des 2026'), findsOneWidget);
    expect(_textContaining(_firstBill), findsNothing);
    await expectMeetsA11yGuidelines(tester);

    await tester.tap(_textContaining('2 cicilan'));
    await tester.pumpAndSettle();
    expect(find.text('$_firstBill|1'), findsOneWidget);
  });
}
