import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/features/tenants/ui/tenant_form_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/fields.dart';
import '../../rent_bills/ui/management_payment_ui_helpers.dart'
    show enterPaymentDateView;
import 'tenant_ui_helpers.dart';

const _room = 'Kamar (wajib)';
const _name = 'Nama lengkap (wajib)';
const _phone = 'Nomor telepon (wajib)';
const _nextPeriodLabel = 'Periode tagihan berikutnya';

final _nextPeriodDate = DateTime.utc(2031, 4, 9, 12);

Future<void> _open(
  WidgetTester tester, {
  required FakeTenantRepository tenants,
  required FakeManagementRentBillRepository managementBills,
  required String path,
}) async {
  useTallScreen(tester);
  await tester.pumpWidget(
    buildTestApp(
      store: InMemorySessionStore(storedSession(role: UserRole.owner)),
      properties: propertiesWithMelati(),
      rooms: FakeRoomRepository(rooms: tenantRooms()),
      tenants: tenants,
      managementRentBills: managementBills,
    ),
  );
  await tester.pumpAndSettle();
  goTo(tester, path);
  await tester.pumpAndSettle();
}

Future<void> _openPayments(
  WidgetTester tester,
  FakeTenantRepository tenants,
  FakeManagementRentBillRepository managementBills,
) async => _open(
  tester,
  tenants: tenants,
  managementBills: managementBills,
  path: '/pembayaran',
);

Future<void> _addTenant(WidgetTester tester) async {
  goTo(tester, '/properti/p1/penyewa/tambah');
  await tester.pumpAndSettle();
  await choose(tester, _room, 'Kamar 09');
  await typeInto(tester, _name, 'Rina Putri');
  await typeInto(tester, _phone, '0812-5520-4471');
  await tapVisible(tester, find.text('Simpan Penyewa'));
}

Future<void> _editTenant(WidgetTester tester) async {
  goTo(tester, '/properti/p1/penyewa/t1/ubah');
  await tester.pumpAndSettle();
  await tapVisible(tester, find.text('Simpan Perubahan'));
}

Finder _billingHint() => find.byWidgetPredicate((widget) {
  if (widget is! Text) return false;
  final copy = (widget.data ?? '').toLowerCase();
  return copy.contains('tagihan pertama') &&
      copy.contains('disimpan') &&
      copy.contains('otomatis');
}, description: 'first and following bill guidance');

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  group('tenant add and edit refresh management payments', () {
    testWidgets('refreshes the cached overview after tenant creation', (
      tester,
    ) async {
      final tenants = FakeTenantRepository();
      final bills = FakeManagementRentBillRepository(items: {'p1': []});
      await _openPayments(tester, tenants, bills);
      await enterPaymentDateView(tester);
      expect(bills.overviewCalls, 1);

      await _addTenant(tester);
      goTo(tester, '/pembayaran');
      await tester.pumpAndSettle();

      expect(bills.overviewCalls, 2);
    });

    testWidgets(
      'does not refresh management payments after rejected creation',
      (tester) async {
        final tenants = FakeTenantRepository()
          ..createScript.queue.add(const ApiFailure.network());
        final bills = FakeManagementRentBillRepository(items: {'p1': []});
        await _openPayments(tester, tenants, bills);
        await enterPaymentDateView(tester);
        expect(bills.overviewCalls, 1);

        await _addTenant(tester);
        expect(find.byType(TenantFormScreen), findsOneWidget);
        goTo(tester, '/pembayaran');
        await tester.pumpAndSettle();

        expect(bills.overviewCalls, 1);
      },
    );

    testWidgets('refreshes the cached overview after tenant editing', (
      tester,
    ) async {
      final tenants = FakeTenantRepository(tenants: sampleTenants());
      final bills = FakeManagementRentBillRepository(items: {'p1': []});
      await _openPayments(tester, tenants, bills);
      await enterPaymentDateView(tester);
      expect(bills.overviewCalls, 1);

      await _editTenant(tester);
      goTo(tester, '/pembayaran');
      await tester.pumpAndSettle();

      expect(bills.overviewCalls, 2);
    });

    testWidgets('does not refresh management payments after rejected edits', (
      tester,
    ) async {
      final tenants = FakeTenantRepository(tenants: sampleTenants())
        ..updateScript.queue.add(const ApiFailure.network());
      final bills = FakeManagementRentBillRepository(items: {'p1': []});
      await _openPayments(tester, tenants, bills);
      await enterPaymentDateView(tester);
      expect(bills.overviewCalls, 1);

      await _editTenant(tester);
      expect(find.byType(TenantFormScreen), findsOneWidget);
      goTo(tester, '/pembayaran');
      await tester.pumpAndSettle();

      expect(bills.overviewCalls, 1);
    });
  });

  testWidgets('refreshes active bills after adding or editing a tenant', (
    tester,
  ) async {
    final tenants = FakeTenantRepository(tenants: sampleTenants());
    final bills = FakeManagementRentBillRepository();
    await _openPayments(tester, tenants, bills);
    expect(bills.listCalls, 1);
    expect(bills.listed.single.propertyId, isNull);

    await _editTenant(tester);
    goTo(tester, '/pembayaran');
    await tester.pumpAndSettle();
    expect(bills.listCalls, 2);

    await _addTenant(tester);
    goTo(tester, '/pembayaran');
    await tester.pumpAndSettle();
    expect(bills.listCalls, 3);
  });

  group('billing boundary and guidance', () {
    testWidgets('shows the API next period with the requested label', (
      tester,
    ) async {
      final tenant = makeTenant(
        id: 't-boundary',
        nextBillDate: _nextPeriodDate,
      );
      await _open(
        tester,
        tenants: FakeTenantRepository(tenants: [tenant]),
        managementBills: FakeManagementRentBillRepository(items: {'p1': []}),
        path: '/properti/p1/penyewa/t-boundary',
      );

      expect(find.text(_nextPeriodLabel), findsOneWidget);
      expect(find.text('9 Apr 2031'), findsOneWidget);
    });

    testWidgets('explains first and later bills on the add form', (
      tester,
    ) async {
      await _open(
        tester,
        tenants: FakeTenantRepository(),
        managementBills: FakeManagementRentBillRepository(items: {'p1': []}),
        path: '/properti/p1/penyewa/tambah',
      );

      expect(_billingHint(), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('explains first and later bills on the edit form', (
      tester,
    ) async {
      await _open(
        tester,
        tenants: FakeTenantRepository(tenants: sampleTenants()),
        managementBills: FakeManagementRentBillRepository(items: {'p1': []}),
        path: '/properti/p1/penyewa/t1/ubah',
      );

      expect(_billingHint(), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });
  });
}
