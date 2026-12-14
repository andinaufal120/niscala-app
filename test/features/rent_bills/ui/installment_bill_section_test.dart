import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/image_chooser.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/features/managers/ui/installment_review_permission_tile.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala/features/rent_bills/ui/installment_bill_section.dart';
import 'package:niscala/features/rent_bills/ui/installment_request_queue_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import 'rent_bill_ui_helpers.dart' show jpegFile;

const _billId = '6b6f1566-02bc-4d11-8ef7-cb4b4563c5a3';
const _requestId = 'e70bd79d-936c-451c-8ad9-da47fb4b03cc';
const _managerId = '7724bcc1-41fc-4c14-a3a6-ad42221312f8';
const _propertyId = '9723f738-279a-4e7d-a598-712651a56f8c';
const _recordedPaymentId = 'b9cbfdbf-692b-45a8-bfef-6ae5d75170c6';
const _pendingPaymentId = '2fdb2e17-0606-47b4-ae25-d4ad2c81b645';
const _networkMessage =
    'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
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

InstallmentPlan _plan({required bool pendingReceipt}) =>
    InstallmentPlan.fromJson({
      ..._summary,
      'canUploadReceipt': true,
      'canRecordCash': true,
      'installments': [
        {..._proposal[0], 'paidAmount': 400000, 'remainingAmount': 0},
        {..._proposal[1], 'paidAmount': 0, 'remainingAmount': 600000},
      ],
      'payments': [
        {
          'id': _recordedPaymentId,
          'amount': 400000,
          'method': 'cash',
          'status': 'recorded',
          'receivedOn': '2026-12-05',
          'reason': null,
        },
        if (pendingReceipt)
          {
            'id': _pendingPaymentId,
            'amount': 200000,
            'method': 'transfer',
            'status': 'awaitingVerification',
            'receivedOn': '2026-12-06',
            'reason': null,
          },
      ],
    })!;

final class _Repository implements InstallmentRepository {
  _Repository({
    required this.requestList,
    this.failRequests = false,
    this.pendingReceipt = false,
  });

  final InstallmentRequestList requestList;
  final bool pendingReceipt;
  final proposalScript = CallScript();
  final uploadScript = CallScript();
  final reasonScript = CallScript();
  final proposals = <List<Installment>>[];
  final uploads = <(String, int, String, Uint8List)>[];
  final reasons = <(String, String, String, String)>[];
  bool failRequests;
  int requestsCalls = 0;
  int planCalls = 0;
  bool canDecide = true;
  final decisions = <(String, String, bool)>[];
  final replacements = <List<Installment>>[];
  final cashAmounts = <int>[];
  final uploadedAmounts = <int>[];

  @override
  Future<InstallmentRequest> replace(
    String billId,
    String requestId,
    int version,
    List<Installment> installments,
  ) async {
    replacements.add(installments);
    return InstallmentRequest.fromJson(_request())!;
  }

  @override
  Future<void> cash(String billId, int amount, DateTime date) async {
    cashAmounts.add(amount);
  }

  @override
  Future<InstallmentRequestList> requests(String billId) async {
    requestsCalls++;
    expect(billId, _billId);
    if (failRequests) throw StateError('Unavailable');
    return requestList;
  }

  @override
  Future<InstallmentPlan> plan(String billId) async {
    planCalls++;
    expect(billId, _billId);
    return _plan(pendingReceipt: pendingReceipt);
  }

  @override
  Future<InstallmentRequest> propose(
    String billId,
    List<Installment> installments,
  ) async {
    expect(billId, _billId);
    proposals.add(List.of(installments));
    final failure = await proposalScript.next();
    if (failure != null) throw failure;
    return InstallmentRequest.fromJson(_request())!;
  }

  @override
  Future<void> upload(
    String billId,
    int amount,
    String filename,
    Uint8List bytes,
  ) async {
    uploads.add((billId, amount, filename, bytes));
    uploadedAmounts.add(amount);
    final failure = await uploadScript.next();
    if (failure != null) throw failure;
  }

  @override
  Future<void> reject(String billId, String paymentId, String reason) async {
    reasons.add(('Tolak bukti', billId, paymentId, reason));
    final failure = await reasonScript.next();
    if (failure != null) throw failure;
  }

  @override
  Future<void> voidPayment(
    String billId,
    String paymentId,
    String reason,
  ) async {
    reasons.add(('Batalkan pembayaran', billId, paymentId, reason));
    final failure = await reasonScript.next();
    if (failure != null) throw failure;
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
  ImageChooser? imageChooser,
  bool largeText = false,
}) async {
  final app = ProviderScope(
    overrides: [
      installmentRepositoryProvider.overrideWithValue(repository),
      if (imageChooser != null)
        imageChooserProvider.overrideWithValue(imageChooser),
    ],
    child: MaterialApp(home: child),
  );
  if (largeText) {
    await pumpAtLargeText(tester, app);
  } else {
    await tester.pumpWidget(app);
  }
  await tester.pumpAndSettle();
}

Finder _inDialog(Finder matching) =>
    find.descendant(of: find.byType(AlertDialog), matching: matching);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pickDate(WidgetTester tester, Finder field) async {
  await _tap(tester, field);
  final picker = find.byType(DatePickerDialog);
  final initial = tester.widget<DatePickerDialog>(picker).initialDate!;
  final localizations = MaterialLocalizations.of(tester.element(picker));
  final day = find.descendant(
    of: picker,
    matching: find.text('${initial.day}'),
  );
  await tester.tap(day.first);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: picker,
      matching: find.text(localizations.okButtonLabel),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _section({
  bool management = false,
  bool installment = false,
  VoidCallback? onChanged,
}) => Scaffold(
  body: SingleChildScrollView(
    child: InstallmentBillSection(
      bill: _bill(installment: installment),
      management: management,
      onChanged: onChanged,
    ),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  group('rupiah amount entry', () {
    for (final invalid in ['-500', '10,5']) {
      testWidgets('rejects $invalid without sending a cash payment', (
        tester,
      ) async {
        final repository = _Repository(
          requestList: _requests(hasRequest: true, status: 'approved'),
        );
        await _pump(
          tester,
          repository: repository,
          child: _section(management: true, installment: true),
        );
        await tester.tap(find.text('Catat tunai'));
        await tester.pumpAndSettle();
        final field = find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextFormField),
            )
            .first;
        await tester.enterText(field, invalid);
        await tester.pump();
        expect(tester.widget<TextFormField>(field).controller!.text, isEmpty);
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();
        expect(repository.cashAmounts, isEmpty);
        expect(find.text('Masukkan jumlah dalam rupiah.'), findsOneWidget);

        await tester.enterText(field, '1000000');
        await tester.pump();
        expect(
          tester.widget<TextFormField>(field).controller!.text,
          '1.000.000',
        );
        await tester.enterText(field, invalid);
        await tester.pump();
        expect(
          tester.widget<TextFormField>(field).controller!.text,
          '1.000.000',
        );
        expect(repository.cashAmounts, isEmpty);
      });
    }

    testWidgets('proposal edit prefill groups amounts and saves integers', (
      tester,
    ) async {
      final repository = _Repository(requestList: _requests(hasRequest: true));
      await _pump(tester, repository: repository, child: _section());
      await tester.tap(find.text('Ubah usulan'));
      await tester.pumpAndSettle();
      final amountFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.keyboardType == TextInputType.number,
        ),
      );
      expect(amountFields, findsNWidgets(2));
      expect(
        tester.widget<TextField>(amountFields.at(0)).controller!.text,
        '400.000',
      );
      expect(
        tester.widget<TextField>(amountFields.at(1)).controller!.text,
        '600.000',
      );
      await tester.enterText(amountFields.at(0), '1000000');
      await tester.pump();
      expect(
        tester.widget<TextField>(amountFields.at(0)).controller!.text,
        '1.000.000',
      );
      await tester.tap(find.text('Kirim usulan'));
      await tester.pumpAndSettle();
      expect(repository.replacements.single.first.amount, 1000000);
      expect(repository.replacements.single.last.amount, 600000);
    });

    testWidgets('cash amount groups input and sends numeric rupiah', (
      tester,
    ) async {
      final repository = _Repository(
        requestList: _requests(hasRequest: true, status: 'approved'),
      );
      await _pump(
        tester,
        repository: repository,
        child: _section(management: true, installment: true),
      );
      await tester.tap(find.text('Catat tunai'));
      await tester.pumpAndSettle();
      final field = find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .first;
      await tester.enterText(field, '1000000');
      await tester.pump();
      expect(tester.widget<TextFormField>(field).controller!.text, '1.000.000');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(repository.cashAmounts, [1000000]);
    });

    testWidgets('transfer amount groups input and sends numeric rupiah', (
      tester,
    ) async {
      final repository = _Repository(
        requestList: _requests(hasRequest: true, status: 'approved'),
      );
      final chooser = FakeImageChooser()
        ..always = PickedImage(
          name: 'receipt.png',
          bytes: Uint8List.fromList([
            0x89,
            0x50,
            0x4e,
            0x47,
            0x0d,
            0x0a,
            0x1a,
            0x0a,
          ]),
        );
      await _pump(
        tester,
        repository: repository,
        child: _section(installment: true),
        imageChooser: chooser,
      );
      await tester.tap(find.text('Unggah bukti cicilan'));
      await tester.pumpAndSettle();
      final field = find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .first;
      await tester.enterText(field, '1.000.000');
      await tester.pump();
      expect(tester.widget<TextFormField>(field).controller!.text, '1.000.000');
      await tester.tap(find.text('Pilih dari galeri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unggah'));
      await tester.pumpAndSettle();
      expect(repository.uploadedAmounts, [1000000]);
    });

    testWidgets('zero cash amount is refused without a request', (
      tester,
    ) async {
      final repository = _Repository(
        requestList: _requests(hasRequest: true, status: 'approved'),
      );
      await _pump(
        tester,
        repository: repository,
        child: _section(management: true, installment: true),
      );
      await tester.tap(find.text('Catat tunai'));
      await tester.pumpAndSettle();
      final field = find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          )
          .first;
      await tester.enterText(field, '0');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(repository.cashAmounts, isEmpty);
      expect(find.text('Masukkan jumlah dalam rupiah.'), findsOneWidget);
    });
  });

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

  group('dismissing while a request is pending', () {
    testWidgets('a proposal can be dismissed and refreshes after success', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repository = _Repository(requestList: _requests(canSubmit: true))
        ..proposalScript.gate = gate;
      var changes = 0;
      await _pump(
        tester,
        repository: repository,
        child: _section(onChanged: () => changes++),
      );
      final requestCallsBefore = repository.requestsCalls;

      await _tap(tester, find.text('Ajukan cicilan'));
      final fields = _inDialog(find.byType(TextField));
      await tester.enterText(fields.at(0), '400000');
      await _pickDate(tester, fields.at(1));
      await tester.enterText(fields.at(2), '600000');
      await _pickDate(tester, fields.at(3));
      final submit = _inDialog(find.text('Kirim usulan'));
      await tester.tap(submit);
      await tester.pump();
      expect(repository.proposals, hasLength(1));
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(_inDialog(find.text('Kembali')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsNothing);
      final action = find.text('Ajukan cicilan');
      final actionButton = find.ancestor(
        of: action,
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      );
      expect(tester.widget<ButtonStyleButton>(actionButton).onPressed, isNull);
      await tester.tap(action);
      await tester.pump();
      expect(repository.proposals, hasLength(1));

      gate.complete();
      await tester.pumpAndSettle();

      expect(changes, 1);
      expect(repository.requestsCalls, greaterThan(requestCallsBefore));
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('an upload can be dismissed and refreshes after success', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repository = _Repository(requestList: _requests())
        ..uploadScript.gate = gate;
      final receipt = jpegFile(name: 'bukti-cicilan.jpg');
      final chooser = FakeImageChooser()..queue.add(receipt);
      var changes = 0;
      await _pump(
        tester,
        repository: repository,
        child: _section(installment: true, onChanged: () => changes++),
        imageChooser: chooser,
      );
      final requestCallsBefore = repository.requestsCalls;
      final planCallsBefore = repository.planCalls;

      await _tap(tester, find.text('Unggah bukti cicilan'));
      await tester.enterText(_inDialog(find.byType(TextField)), '250000');
      await _tap(tester, _inDialog(find.text('Pilih dari galeri')));
      final submit = _inDialog(find.text('Unggah'));
      await tester.tap(submit);
      await tester.pump();
      expect(repository.uploads, hasLength(1));
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(_inDialog(find.text('Kembali')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsNothing);
      final action = find.text('Unggah bukti cicilan');
      final actionButton = find.ancestor(
        of: action,
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      );
      expect(tester.widget<ButtonStyleButton>(actionButton).onPressed, isNull);
      await tester.tap(action);
      await tester.pump();
      expect(repository.uploads, hasLength(1));

      gate.complete();
      await tester.pumpAndSettle();

      expect(changes, 1);
      expect(repository.requestsCalls, greaterThan(requestCallsBefore));
      expect(repository.planCalls, greaterThan(planCallsBefore));
      expect(find.byType(AlertDialog), findsNothing);
    });

    for (final (action, paymentId, pendingReceipt, useSystemBack) in [
      ('Tolak bukti', _pendingPaymentId, true, true),
      ('Batalkan pembayaran', _recordedPaymentId, false, false),
    ]) {
      testWidgets(
        '$action can be dismissed while pending and refreshes on success',
        (tester) async {
          final gate = Completer<void>();
          final repository = _Repository(
            requestList: _requests(),
            pendingReceipt: pendingReceipt,
          )..reasonScript.gate = gate;
          var changes = 0;
          await _pump(
            tester,
            repository: repository,
            child: _section(
              management: true,
              installment: true,
              onChanged: () => changes++,
            ),
          );
          final requestCallsBefore = repository.requestsCalls;
          final planCallsBefore = repository.planCalls;

          await _tap(tester, find.text(action));
          const reason = 'Pencatatan perlu dikoreksi sesuai bukti yang ada.';
          await tester.enterText(_inDialog(find.byType(TextField)), reason);
          final submit = _inDialog(find.text('Konfirmasi'));
          await tester.tap(submit);
          await tester.pump();
          expect(repository.reasons, [(action, _billId, paymentId, reason)]);
          expect(find.byType(AlertDialog), findsOneWidget);

          if (useSystemBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(_inDialog(find.text('Kembali')));
          }
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.byType(AlertDialog), findsNothing);
          final actionFinder = find.text(action);
          final actionButton = find.ancestor(
            of: actionFinder,
            matching: find.byWidgetPredicate(
              (widget) => widget is ButtonStyleButton,
            ),
          );
          expect(
            tester.widget<ButtonStyleButton>(actionButton).onPressed,
            isNull,
          );
          await tester.tap(actionFinder);
          await tester.pump();
          expect(repository.reasons, hasLength(1));

          gate.complete();
          await tester.pumpAndSettle();

          expect(changes, 1);
          expect(repository.requestsCalls, greaterThan(requestCallsBefore));
          expect(repository.planCalls, greaterThan(planCallsBefore));
          expect(find.byType(AlertDialog), findsNothing);
        },
      );
    }
  });

  group('payment draft recovery', () {
    testWidgets('transfer failure keeps the amount and selected receipt', (
      tester,
    ) async {
      final repository = _Repository(requestList: _requests())
        ..uploadScript.queue.add(const ApiFailure.network());
      final receipt = jpegFile(name: 'bukti-cicilan.jpg');
      final chooser = FakeImageChooser()..queue.add(receipt);
      var changes = 0;
      await _pump(
        tester,
        repository: repository,
        child: _section(installment: true, onChanged: () => changes++),
        imageChooser: chooser,
        largeText: true,
      );

      await _tap(tester, find.text('Unggah bukti cicilan'));
      final amount = _inDialog(find.byType(TextField));
      await tester.enterText(amount, '250000');
      await _tap(tester, _inDialog(find.text('Pilih dari galeri')));
      final submit = _inDialog(find.text('Unggah'));
      await _tap(tester, submit);
      await tester.pump(const Duration(seconds: 6));

      expect(repository.uploads, hasLength(1));
      expect(changes, 0);
      expect(tester.widget<TextField>(amount).controller!.text, '250.000');
      expect(_inDialog(find.text(receipt.name)), findsOneWidget);
      expect(_inDialog(find.text(_networkMessage)), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);

      final gate = Completer<void>();
      repository.uploadScript.gate = gate;
      await tester.tap(submit);
      await tester.pump();
      expect(repository.uploads, hasLength(2));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(changes, 0);
      gate.complete();
      await tester.pumpAndSettle();

      for (final (billId, amount, filename, bytes) in repository.uploads) {
        expect((billId, amount, filename), (_billId, 250000, receipt.name));
        expect(bytes, orderedEquals(receipt.bytes));
      }
      expect(chooser.requested, [ImageOrigin.gallery]);
      expect(changes, 1);
      expect(find.byType(AlertDialog), findsNothing);

      await _tap(tester, find.text('Unggah bukti cicilan'));
      expect(tester.widget<TextField>(amount).controller!.text, isEmpty);
      expect(_inDialog(find.text(receipt.name)), findsNothing);
    });

    for (final (action, paymentId, failure, message) in [
      (
        'Tolak bukti',
        _pendingPaymentId,
        const ApiFailure(code: 'FORBIDDEN', statusCode: 403),
        'Anda tidak memiliki akses untuk tindakan ini.',
      ),
      (
        'Batalkan pembayaran',
        _recordedPaymentId,
        const ApiFailure.network(),
        _networkMessage,
      ),
    ]) {
      testWidgets('$action retains the reason after a failed save', (
        tester,
      ) async {
        final repository = _Repository(
          requestList: _requests(),
          pendingReceipt: action == 'Tolak bukti',
        )..reasonScript.queue.add(failure);
        var changes = 0;
        await _pump(
          tester,
          repository: repository,
          child: _section(
            management: true,
            installment: true,
            onChanged: () => changes++,
          ),
        );

        await _tap(tester, find.text(action));
        const reason = 'Pencatatan perlu dikoreksi sesuai bukti yang ada.';
        final field = _inDialog(find.byType(TextField));
        await tester.enterText(field, reason);
        final submit = _inDialog(find.text('Konfirmasi'));
        await _tap(tester, submit);
        await tester.pump(const Duration(seconds: 6));

        expect(repository.reasons, [(action, _billId, paymentId, reason)]);
        expect(changes, 0);
        expect(tester.widget<TextField>(field).controller!.text, reason);
        expect(_inDialog(find.text(message)), findsOneWidget);
        await expectMeetsA11yGuidelines(tester);

        await _tap(tester, submit);

        expect(repository.reasons, [
          (action, _billId, paymentId, reason),
          (action, _billId, paymentId, reason),
        ]);
        expect(changes, 1);
        expect(find.byType(AlertDialog), findsNothing);
      });
    }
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
