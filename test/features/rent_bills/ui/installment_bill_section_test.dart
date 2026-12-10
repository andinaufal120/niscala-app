import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/features/managers/ui/installment_review_permission_tile.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala/features/rent_bills/ui/installment_bill_section.dart';
import 'package:niscala/features/rent_bills/ui/installment_request_queue_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';

const _billId = '6b6f1566-02bc-4d11-8ef7-cb4b4563c5a3';
const _requestId = 'e70bd79d-936c-451c-8ad9-da47fb4b03cc';
const _managerId = '7724bcc1-41fc-4c14-a3a6-ad42221312f8';
const _propertyId = '9723f738-279a-4e7d-a598-712651a56f8c';
const _summary = <String, Object>{
  'paidAmount': 400000,
  'remainingAmount': 600000,
  'overdueAmount': 0,
  'nextDueDate': '2026-12-20',
};
const _proposal = [
  {'amount': 400000, 'dueDate': '2026-12-05'},
  {'amount': 600000, 'dueDate': '2026-12-20'},
];

RentBill _bill({bool installment = false}) => RentBill.fromJson({
  'id': _billId,
  'tenant': {'id': 'tenant', 'name': 'Budi'},
  'room': {'id': 'room', 'number': '12'},
  'property': {'id': _propertyId, 'name': 'Kost Mawar'},
  'periodStart': '2026-12-01',
  'periodEnd': '2026-12-31',
  'dueDate': '2026-12-01',
  'amount': 1000000,
  'payment': {
    'status': 'unpaid',
    'method': null,
    'paidOn': null,
    'hasReceipt': false,
    'rejectionReason': null,
  },
  'daysOverdue': 0,
  'isCurrent': true,
  'canUploadReceipt': !installment,
  'bankAccount': {
    'bankName': 'Bank Niscala',
    'accountNumber': '123456789',
    'accountHolderName': 'Kost Mawar',
  },
  'statusChanges': [],
  if (installment) 'installmentPlan': _summary,
})!;

Map<String, Object> _request({
  bool canDecide = false,
  String status = 'pending',
}) => {
  'id': _requestId,
  'rentBillId': _billId,
  'status': status,
  'version': 2,
  'installments': _proposal,
  'revisions': [
    {
      'version': 1,
      'installments': [
        {'amount': 500000, 'dueDate': '2026-12-05'},
        {'amount': 500000, 'dueDate': '2026-12-20'},
      ],
    },
    {'version': 2, 'installments': _proposal},
  ],
  'canDecide': canDecide,
};

InstallmentRequestList _requests({
  bool canSubmit = false,
  bool hasRequest = false,
  bool canDecide = false,
  String status = 'pending',
}) => InstallmentRequestList.fromJson({
  'canSubmit': canSubmit,
  'items': [if (hasRequest) _request(canDecide: canDecide, status: status)],
})!;

InstallmentPlan _plan() => InstallmentPlan.fromJson({
  ..._summary,
  'canUploadReceipt': true,
  'canRecordCash': true,
  'installments': [
    {..._proposal[0], 'paidAmount': 400000, 'remainingAmount': 0},
    {..._proposal[1], 'paidAmount': 0, 'remainingAmount': 600000},
  ],
  'payments': [
    {
      'id': 'b9cbfdbf-692b-45a8-bfef-6ae5d75170c6',
      'amount': 400000,
      'method': 'cash',
      'status': 'recorded',
      'receivedOn': '2026-12-05',
      'reason': null,
    },
  ],
})!;

final class _Repository implements InstallmentRepository {
  _Repository({required this.requestList, this.failRequests = false});

  final InstallmentRequestList requestList;
  bool failRequests;
  bool canDecide = true;
  final decisions = <(String, String, bool)>[];

  @override
  Future<InstallmentRequestList> requests(String billId) async {
    expect(billId, _billId);
    if (failRequests) throw StateError('Unavailable');
    return requestList;
  }

  @override
  Future<InstallmentPlan> plan(String billId) async {
    expect(billId, _billId);
    return _plan();
  }

  @override
  Future<InstallmentRequestList> pendingRequests() async => requestList;

  @override
  Future<bool> reviewPermission(String managerId, String propertyId) async {
    expect(managerId, _managerId);
    expect(propertyId, _propertyId);
    return canDecide;
  }

  @override
  Future<void> setReviewPermission(
    String managerId,
    String propertyId, {
    required bool canDecide,
  }) async {
    decisions.add((managerId, propertyId, canDecide));
    this.canDecide = canDecide;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester, {
  required _Repository repository,
  required Widget child,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [installmentRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(home: child),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _section({bool management = false, bool installment = false}) =>
    Scaffold(
      body: SingleChildScrollView(
        child: InstallmentBillSection(
          bill: _bill(installment: installment),
          management: management,
        ),
      ),
    );

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  group('installment request controls', () {
    testWidgets('offers a proposal when the server allows one', (tester) async {
      await _pump(
        tester,
        repository: _Repository(requestList: _requests(canSubmit: true)),
        child: _section(),
      );

      expect(find.text('Ajukan cicilan'), findsOneWidget);
      expect(find.text('Ubah usulan'), findsNothing);
      expect(find.text('Tarik permintaan'), findsNothing);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('has no proposal action when the server disallows one', (
      tester,
    ) async {
      await _pump(
        tester,
        repository: _Repository(requestList: _requests()),
        child: _section(),
      );

      expect(find.text('Ajukan cicilan'), findsNothing);
      expect(find.text('Tarik permintaan'), findsNothing);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('a tenant can replace or withdraw a pending proposal', (
      tester,
    ) async {
      await _pump(
        tester,
        repository: _Repository(requestList: _requests(hasRequest: true)),
        child: _section(),
      );

      expect(find.text('Ubah usulan'), findsOneWidget);
      expect(find.text('Tarik permintaan'), findsOneWidget);
      expect(find.text('Setujui'), findsNothing);
      expect(find.text('Tolak'), findsNothing);
    });

    testWidgets(
      'a restricted manager sees the proposal without decision actions',
      (tester) async {
        await _pump(
          tester,
          repository: _Repository(requestList: _requests(hasRequest: true)),
          child: _section(management: true),
        );

        expect(find.textContaining('400.000'), findsWidgets);
        expect(find.text('Setujui'), findsNothing);
        expect(find.text('Tolak'), findsNothing);
        expect(find.text('Ubah usulan'), findsNothing);
      },
    );

    testWidgets('management with permission can approve or decline', (
      tester,
    ) async {
      await _pump(
        tester,
        repository: _Repository(
          requestList: _requests(hasRequest: true, canDecide: true),
        ),
        child: _section(management: true),
      );

      expect(find.text('Setujui'), findsOneWidget);
      expect(find.text('Tolak'), findsOneWidget);
      expect(find.text('Tarik permintaan'), findsNothing);
    });
  });

  group('approved schedule', () {
    testWidgets('a tenant sees the remaining balance and can upload proof', (
      tester,
    ) async {
      await _pump(
        tester,
        repository: _Repository(
          requestList: _requests(hasRequest: true, status: 'approved'),
        ),
        child: _section(installment: true),
      );

      expect(find.textContaining('Sisa tagihan'), findsWidgets);
      expect(find.textContaining('600.000'), findsWidgets);
      expect(find.text('Unggah bukti cicilan'), findsOneWidget);
      expect(find.text('Ubah usulan'), findsNothing);
      expect(find.text('Catat tunai'), findsNothing);
    });

    testWidgets('a restricted manager can still record and correct payments', (
      tester,
    ) async {
      await _pump(
        tester,
        repository: _Repository(
          requestList: _requests(hasRequest: true, status: 'approved'),
        ),
        child: _section(management: true, installment: true),
      );

      expect(find.text('Catat tunai'), findsOneWidget);
      expect(find.text('Batalkan pembayaran'), findsOneWidget);
      expect(find.text('Unggah bukti cicilan'), findsNothing);
      expect(find.text('Setujui'), findsNothing);
    });

    testWidgets('an approved schedule remains legible at large text size', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _pump(
        tester,
        repository: _Repository(
          requestList: _requests(hasRequest: true, status: 'approved'),
        ),
        child: _section(management: true, installment: true),
      );

      expect(tester.takeException(), isNull);
      await expectMeetsA11yGuidelines(tester);
    });
  });

  testWidgets('a request loading error offers the shared retry action', (
    tester,
  ) async {
    final repository = _Repository(
      requestList: _requests(canSubmit: true),
      failRequests: true,
    );
    await _pump(tester, repository: repository, child: _section());

    expect(find.byType(ErrorView), findsOneWidget);
    await expectMeetsA11yGuidelines(tester);
    repository.failRequests = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Ajukan cicilan'), findsOneWidget);
  });

  testWidgets('changing a manager permission targets its property', (
    tester,
  ) async {
    final repository = _Repository(requestList: _requests());
    await _pump(
      tester,
      repository: repository,
      child: Scaffold(
        body: InstallmentReviewPermissionTile(
          managerId: _managerId,
          property: ManagerProperty(
            id: _propertyId,
            name: 'Kost Mawar',
            address: 'Jalan Mawar 1',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Boleh memutuskan permintaan cicilan'));
    await tester.pumpAndSettle();
    expect(repository.decisions, [(_managerId, _propertyId, false)]);
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('management can open a populated installment queue', (
    tester,
  ) async {
    await _pump(
      tester,
      repository: _Repository(
        requestList: _requests(hasRequest: true, canDecide: true),
      ),
      child: const InstallmentRequestQueueScreen(),
    );

    expect(find.text('Permintaan cicilan'), findsWidgets);
    await expectMeetsA11yGuidelines(tester);
  });
}
