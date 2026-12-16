import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/features/rent_bills/ui/rent_bill_detail_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import 'management_payment_ui_helpers.dart';

const _active = 'Tagihan aktif';
const _activeStatuses = [
  PaymentStatus.unpaid,
  PaymentStatus.awaitingVerification,
  PaymentStatus.rejected,
];

final _pastDue = DateTime.utc(2026, 9, 7);

List<RentBill> _bills() => [
  makeRentBill(
    id: 'old',
    tenantName: 'Dewi Lestari',
    propertyName: 'Kos Melati',
    roomNumber: 'D8',
    amount: 870000,
    periodStart: DateTime.utc(2026, 9, 1),
    periodEnd: DateTime.utc(2026, 9, 30),
    dueDate: _pastDue,
    isCurrent: false,
    daysOverdue: 42,
  ),
  makeRentBill(
    id: 'review',
    propertyId: 'p2',
    propertyName: 'Kos Mawar',
    tenantName: 'Lina Putri',
    roomNumber: 'B2',
    amount: 930000,
    status: PaymentStatus.awaitingVerification,
  ),
  makeRentBill(
    id: 'rejected',
    propertyId: 'p2',
    propertyName: 'Kos Mawar',
    tenantName: 'Rina Wati',
    roomNumber: 'B3',
    amount: 950000,
    status: PaymentStatus.rejected,
  ),
  makeRentBill(
    id: 'paid',
    tenantName: 'Sudah Bayar',
    status: PaymentStatus.paid,
  ),
];

FakeManagementRentBillRepository _repository({List<RentBill>? bills}) =>
    FakeManagementRentBillRepository(
      bills: bills ?? _bills(),
      items: {'p1': melatiItems(), 'p2': mawarItems()},
    );

void _expectActiveScope(FakeManagementRentBillRepository repo, String? scope) {
  final request = repo.listed.last;
  expect(request.propertyId, scope);
  expect(request.tenantId, isNull);
  expect(request.statuses, unorderedEquals(_activeStatuses));
}

Finder _rowLabel(String first, String second) => find.bySemanticsLabel(
  RegExp('$first[\\s\\S]*$second|$second[\\s\\S]*$first'),
);

void main() {
  setUpAll(initializeIndonesianDates);

  for (final role in [UserRole.owner, UserRole.manager]) {
    testWidgets('opens the role-scoped active bill list for $role', (
      tester,
    ) async {
      final repo = _repository();
      await pumpManagementPayments(tester, management: repo, role: role);

      expect(find.text(_active), findsOneWidget);
      expect(find.text(allPaymentProperties), findsOneWidget);
      expect(repo.listed, hasLength(1));
      _expectActiveScope(repo, null);
      expect(repo.overviewCalls, 0);
      expect(find.text('Sudah Bayar'), findsNothing);
      expect(find.text('Dewi Lestari'), findsOneWidget);
      expect(find.text('Lina Putri'), findsOneWidget);
      expect(find.text('Rina Wati'), findsOneWidget);
      expect(find.text('Belum Bayar'), findsOneWidget);
      expect(find.text('Menunggu Verifikasi'), findsOneWidget);
      expect(find.text('Ditolak'), findsOneWidget);
    });
  }

  testWidgets('keeps API order and shows the older bill details together', (
    tester,
  ) async {
    final repo = _repository();
    await pumpManagementPayments(tester, management: repo);

    final names = ['Dewi Lestari', 'Lina Putri', 'Rina Wati'];
    final tops = [
      for (final name in names) tester.getTopLeft(find.text(name)).dy,
    ];
    expect(tops[0], lessThan(tops[1]));
    expect(tops[1], lessThan(tops[2]));
    final handle = tester.ensureSemantics();
    try {
      await tester.pump();
      final label = _rowLabel('Dewi Lestari', 'Kos Melati');
      expect(label, findsOneWidget);
      final row = tester.getSemantics(label);
      for (final fact in [
        'D8',
        formatRupiah(870000),
        formatDate(_pastDue),
        'Belum Bayar',
        '42',
      ]) {
        expect(row.label, contains(fact));
      }
    } finally {
      handle.dispose();
    }
  });

  testWidgets('opening an active bill goes directly to its detail', (
    tester,
  ) async {
    final repo = _repository();
    await pumpManagementPayments(
      tester,
      management: repo,
      rentBills: FakeRentBillRepository(bills: _bills()),
    );

    await tester.tap(find.text('Dewi Lestari'));
    await tester.pumpAndSettle();

    expect(currentUri(tester).path, billPath('old'));
    expect(find.byType(RentBillDetailScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets(
    'selecting and clearing a property scopes active bills in place',
    (tester) async {
      final repo = _repository();
      await pumpManagementPayments(tester, management: repo);

      await chooseProperty(
        tester,
        current: allPaymentProperties,
        target: 'Kos Mawar',
      );

      _expectActiveScope(repo, 'p2');
      expect(find.text('Dewi Lestari'), findsNothing);
      expect(find.text('Lina Putri'), findsOneWidget);
      expect(currentUri(tester).path, overviewPath);

      await chooseProperty(
        tester,
        current: 'Kos Mawar',
        target: allPaymentProperties,
      );

      expect(find.text('Dewi Lestari'), findsOneWidget);
      expect(repo.overviewCalls, 0);
    },
  );

  testWidgets('date view waits for a property and cancel keeps active bills', (
    tester,
  ) async {
    final repo = _repository();
    await pumpManagementPayments(tester, management: repo);

    await tester.tap(find.text(paymentDateView));
    await tester.pumpAndSettle();
    expect(repo.overviewCalls, 0);
    expect(find.text('Pilih properti'), findsOneWidget);

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.text('Pilih properti'), findsNothing);
    expect(find.text('Dewi Lestari'), findsOneWidget);
    expect(repo.overviewCalls, 0);

    await enterPaymentDateView(tester, property: 'Kos Mawar');
    expect(repo.calls, contains('overview:p2'));
    expect(isTodayOrNull(repo.overviewDates.single), isTrue);
    expect(find.text('Lina'), findsOneWidget);
    expect(find.text('Agus Salim'), findsNothing);
    expect(
      find.textContaining(RegExp('periode', caseSensitive: false)),
      findsWidgets,
    );
  });

  testWidgets('date view uses the property already selected', (tester) async {
    final repo = _repository();
    await pumpManagementPayments(tester, management: repo);
    await chooseProperty(
      tester,
      current: allPaymentProperties,
      target: 'Kos Mawar',
    );

    await tester.tap(find.text(paymentDateView));
    await tester.pumpAndSettle();

    expect(find.text('Pilih properti'), findsNothing);
    expect(repo.calls, contains('overview:p2'));
    expect(find.text('Lina'), findsOneWidget);
  });

  for (final (label, path) in [
    ('Menunggu Verifikasi', '/pembayaran/verifikasi'),
    ('Catat Pembayaran Tunai', '/pembayaran/tunai'),
    ('Risiko Pembayaran', '/pembayaran/risiko'),
  ]) {
    testWidgets(
      'chooses a property before opening $label from all properties',
      (tester) async {
        final repo = _repository();
        await pumpManagementPayments(tester, management: repo);

        await choosePaymentAction(tester, label, property: 'Kos Mawar');

        expect(currentUri(tester).path, path);
        expect(currentUri(tester).queryParameters['properti'], 'p2');
        expect(repo.overviewCalls, 0);
      },
    );
  }

  testWidgets('installment requests open without a property', (tester) async {
    await pumpManagementPayments(tester, management: _repository());

    await choosePaymentAction(tester, 'Permintaan cicilan');

    expect(find.text('Pilih properti'), findsNothing);
    expect(currentUri(tester).path, '/pembayaran/cicilan');
  });

  testWidgets('failed active bills are retried in their original scope', (
    tester,
  ) async {
    final repo = _repository()
      ..listScript.queue.add(const ApiFailure.network());
    await pumpManagementPayments(tester, management: repo);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(errorMessage('NETWORK_ERROR')), findsOneWidget);
    _expectActiveScope(repo, null);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(repo.listed, hasLength(2));
    _expectActiveScope(repo, null);
    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('Dewi Lestari'), findsOneWidget);
  });

  testWidgets('shows loading while the active bills request is held', (
    tester,
  ) async {
    final repo = _repository()..listScript.gate = Completer<void>();
    await pumpManagementPayments(tester, management: repo, settle: false);

    expectLoading(tester);
    expect(find.text('Dewi Lestari'), findsNothing);
    expect(find.byType(EmptyState), findsNothing);
  });

  testWidgets('shows an empty state when there are no active bills', (
    tester,
  ) async {
    final repo = _repository(bills: []);
    await pumpManagementPayments(tester, management: repo);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text(allPaymentProperties), findsOneWidget);
    _expectActiveScope(repo, null);
  });

  for (final (state, create) in [
    ('loaded', _repository),
    ('empty', () => _repository(bills: [])),
    (
      'failed',
      () => _repository()..listScript.always = const ApiFailure.network(),
    ),
  ]) {
    testWidgets('active bills meet accessibility guidelines when $state', (
      tester,
    ) async {
      await pumpManagementPayments(tester, management: create());
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('active bills fit at 200 percent text when $state', (
      tester,
    ) async {
      await pumpManagementPayments(
        tester,
        management: create(),
        largeText: true,
      );
      expect(tester.takeException(), isNull);
      if (state == 'loaded') {
        await tester.scrollUntilVisible(
          find.text('Rina Wati'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('all payment actions remain reachable at 200 percent text', (
    tester,
  ) async {
    await pumpManagementPayments(
      tester,
      management: _repository(),
      largeText: true,
    );

    await openPaymentActions(tester);

    for (final label in [
      'Menunggu Verifikasi',
      'Catat Pembayaran Tunai',
      'Risiko Pembayaran',
      'Permintaan cicilan',
    ]) {
      // The chosen widget may render actions in a menu or a sheet.
      expect(find.text(label), findsWidgets);
    }
    expect(tester.takeException(), isNull);
    await expectMeetsA11yGuidelines(tester);
  });
}
