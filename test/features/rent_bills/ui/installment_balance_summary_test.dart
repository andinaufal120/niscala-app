import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import 'management_payment_ui_helpers.dart';

const _billId = 'bill-with-installments';
const _tenantDetailPath = '/penyewa/pembayaran/tagihan/$_billId';
const _originalAmount = r'(?:Nominal|Jumlah)?\s*[Tt]agihan (?:awal|asli|pokok)';
const _remainingAmount = r'[Ss]isa (?:tagihan|cicilan)';
const _nextDueDate = r'[Jj]atuh tempo (?:cicilan )?berikutnya';

class _RetryingSchedule implements InstallmentRepository {
  int planCalls = 0;

  @override
  Future<InstallmentPlan> plan(String billId) async {
    planCalls++;
    if (planCalls == 1) throw const ApiFailure.network();
    return InstallmentPlan(
      canRecordCash: false,
      canUploadReceipt: false,
      nextDueDate: day(11, 27),
      overdueAmount: 0,
      paidAmount: 670000,
      remainingAmount: 300000,
    );
  }

  @override
  Future<InstallmentRequestList> requests(String billId) async =>
      InstallmentRequestList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnavailableSchedule implements InstallmentRepository {
  @override
  Future<InstallmentRequestList> requests(String billId) async =>
      InstallmentRequestList();

  @override
  Future<InstallmentPlan> plan(String billId) async =>
      throw const ApiFailure.network();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

RentBill _installmentBill({
  required DateTime? nextDue,
  int remaining = 310000,
}) =>
    makeRentBill(
        id: _billId,
        amount: 970000,
        status: remaining == 0 ? PaymentStatus.paid : PaymentStatus.unpaid,
        canUploadReceipt: false,
      )
      ..installmentPlan = InstallmentPlanSummary(
        paidAmount: 970000 - remaining,
        remainingAmount: remaining,
        overdueAmount: 0,
        nextDueDate: nextDue,
      );

Future<void> _open(
  WidgetTester tester, {
  required UserRole role,
  required String path,
  required List<RentBill> bills,
  bool largeText = false,
  InstallmentRepository? installments,
}) async {
  final app = buildTestApp(
    store: InMemorySessionStore(storedSession(role: role)),
    rentBills: FakeRentBillRepository(bills: bills),
    installments: installments ?? _UnavailableSchedule(),
    properties: oneProperty(),
  );
  if (largeText) {
    await pumpAtLargeText(tester, app);
  } else {
    useTallScreen(tester);
    await tester.pumpWidget(app);
  }
  await tester.pumpAndSettle();
  goTo(tester, path);
  await tester.pumpAndSettle();
}

String _visibleText(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
    .join(' ')
    .replaceAll(RegExp(r'\s+'), ' ');

Matcher _labeledValue(String label, String value) =>
    matches(RegExp('$label\\s*:?\\s*${RegExp.escape(value)}'));

void main() {
  setUpAll(initializeIndonesianDates);

  for (final (name, role, path) in [
    ('tenant payments list', UserRole.tenant, paymentsPath),
    ('tenant bill detail', UserRole.tenant, _tenantDetailPath),
    ('management bill detail', UserRole.owner, billPath(_billId)),
  ]) {
    testWidgets('$name distinguishes installment balance and original bill', (
      tester,
    ) async {
      await _open(
        tester,
        role: role,
        path: path,
        bills: [_installmentBill(nextDue: day(11, 20))],
        largeText: path == paymentsPath,
      );

      final content = _visibleText(tester);
      expect(content, _labeledValue(_originalAmount, 'Rp970.000'));
      expect(content, _labeledValue(_remainingAmount, 'Rp310.000'));
      expect(content, _labeledValue(_nextDueDate, '20 Nov 2026'));
      expect(content, isNot(_labeledValue(_nextDueDate, '5 Nov 2026')));
    });
  }

  testWidgets('shows a zero balance without borrowing the original due date', (
    tester,
  ) async {
    await _open(
      tester,
      role: UserRole.tenant,
      path: _tenantDetailPath,
      bills: [_installmentBill(nextDue: null, remaining: 0)],
    );

    final content = _visibleText(tester);
    expect(content, _labeledValue(_remainingAmount, 'Rp0'));
    expect(content, isNot(_labeledValue(_nextDueDate, '5 Nov 2026')));
    expect(content, isNot(matches(RegExp('$_nextDueDate\\s*:?\\s*\\d'))));
  });

  for (final (name, role, path) in [
    ('tenant', UserRole.tenant, _tenantDetailPath),
    ('management', UserRole.owner, billPath(_billId)),
  ]) {
    testWidgets('$name detail retains the summary while the plan is unavailable and uses the retried plan', (
      tester,
    ) async {
      final schedule = _RetryingSchedule();
      await _open(
        tester,
        role: role,
        path: path,
        bills: [_installmentBill(nextDue: day(11, 20), remaining: 650000)],
        installments: schedule,
      );

      var content = _visibleText(tester);
      expect(content, _labeledValue(_remainingAmount, 'Rp650.000'));
      expect(content, _labeledValue(_nextDueDate, '20 Nov 2026'));
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(schedule.planCalls, 1);

      await tapVisible(tester, find.text('Coba lagi'));

      content = _visibleText(tester);
      expect(schedule.planCalls, 2);
      expect(content, _labeledValue(_remainingAmount, 'Rp300.000'));
      expect(content, isNot(_labeledValue(_remainingAmount, 'Rp650.000')));
      expect(content, _labeledValue(_nextDueDate, '27 Nov 2026'));
      expect(content, isNot(_labeledValue(_nextDueDate, '20 Nov 2026')));
      expect(RegExp(_remainingAmount).allMatches(content), hasLength(1));
    });
  }

  testWidgets('ordinary tenant bills keep their due date and transfer action', (
    tester,
  ) async {
    await _open(
      tester,
      role: UserRole.tenant,
      path: paymentsPath,
      bills: [
        makeRentBill(),
        _installmentBill(nextDue: day(11, 20)),
      ],
    );

    expect(
      inBill('Rp800.000', find.text('Jatuh tempo 5 Nov 2026')),
      findsOneWidget,
    );
    expect(inBill('Rp800.000', find.text('Transfer sekarang')), findsOneWidget);
    expect(
      inBill('Rp800.000', find.textContaining(RegExp(_remainingAmount))),
      findsNothing,
    );
  });
}
