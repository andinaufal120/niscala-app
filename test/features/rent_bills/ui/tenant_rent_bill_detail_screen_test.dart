import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/widgets/detail_app_bar.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/features/rent_bills/ui/receipt_view_screen.dart';
import 'package:niscala/features/rent_bills/ui/upload_receipt_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import 'rent_bill_ui_helpers.dart';

const _id = 'bill-older';
const _path = '/penyewa/pembayaran/tagihan/$_id';
const _transfer = 'Transfer sekarang';
const _reupload = 'Unggah ulang bukti';
const _receipt = 'Lihat bukti';
const _reason = 'Foto sebelumnya tidak dapat dibaca.';

FakeRentBillRepository _repo({
  PaymentStatus status = PaymentStatus.unpaid,
  bool? hasReceipt,
  bool? canUploadReceipt,
}) => FakeRentBillRepository(
  bills: [
    makeRentBill(
      id: _id,
      amount: 970000,
      periodStart: day(10, 1),
      periodEnd: day(10, 31),
      dueDate: day(10, 5),
      status: status,
      rejectionReason: status == PaymentStatus.rejected ? _reason : null,
      hasReceipt: hasReceipt,
      canUploadReceipt: canUploadReceipt,
      isCurrent: false,
    ),
    makeRentBill(id: 'another-bill'),
  ],
);

Future<void> _open(
  WidgetTester tester,
  FakeRentBillRepository repo, {
  bool settle = true,
  bool largeText = false,
}) => pumpRentBillApp(
  tester,
  repo,
  path: _path,
  settle: settle,
  largeText: largeText,
);

void main() {
  testWidgets('shows the current facts of the requested bill', (tester) async {
    final repo = _repo(status: PaymentStatus.rejected);
    await _open(tester, repo);

    expect(repo.calls, contains('get:$_id'));
    expect(repo.calls, isNot(contains('get:another-bill')));
    expect(find.byType(DetailAppBar), findsOneWidget);
    expect(find.text('Rp970.000'), findsOneWidget);
    expect(find.textContaining(RegExp(r'(^|\D)1 Okt 2026')), findsOneWidget);
    expect(find.textContaining('31 Okt 2026'), findsOneWidget);
    expect(find.textContaining('5 Okt 2026'), findsOneWidget);
    expect(find.text('Ditolak'), findsOneWidget);
    expect(find.textContaining(_reason), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  for (final (status, action) in [
    (PaymentStatus.unpaid, _transfer),
    (PaymentStatus.rejected, _reupload),
    (PaymentStatus.awaitingVerification, _receipt),
  ]) {
    testWidgets('the available $action action opens the requested bill', (
      tester,
    ) async {
      final repo = _repo(status: status);
      await _open(tester, repo);

      for (final label in [_transfer, _reupload, _receipt]) {
        expect(
          find.text(label),
          label == action ? findsOneWidget : findsNothing,
        );
      }
      await tapVisible(tester, find.text(action));

      if (action == _receipt) {
        final screen = tester.widget<ReceiptViewScreen>(
          find.byType(ReceiptViewScreen),
        );
        expect(screen.billId, _id);
      } else {
        final screen = tester.widget<UploadReceiptScreen>(
          find.byType(UploadReceiptScreen),
        );
        expect(screen.billId, _id);
      }
    });
  }

  for (final (status, label, hasReceipt, canUploadReceipt) in [
    (PaymentStatus.unpaid, 'Belum Bayar', false, false),
    (PaymentStatus.rejected, 'Ditolak', true, false),
    (PaymentStatus.awaitingVerification, 'Menunggu Verifikasi', false, false),
    (PaymentStatus.paid, 'Lunas', true, false),
  ]) {
    testWidgets('$label hides unavailable bill actions', (tester) async {
      await _open(
        tester,
        _repo(
          status: status,
          hasReceipt: hasReceipt,
          canUploadReceipt: canUploadReceipt,
        ),
      );

      expect(find.text(label), findsOneWidget);
      for (final action in [_transfer, _reupload, _receipt]) {
        expect(find.text(action), findsNothing);
      }
    });
  }

  testWidgets('identifies the loading state', (tester) async {
    final gate = Completer<void>();
    final repo = _repo()..getScript.gate = gate;
    await _open(tester, repo, settle: false);

    final semantics = tester.ensureSemantics();
    try {
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Memuat'), findsOneWidget);
      expect(find.text('Rp970.000'), findsNothing);
      await expectMeetsA11yGuidelines(tester);
    } finally {
      semantics.dispose();
      gate.complete();
    }
    await tester.pumpAndSettle();
  });

  testWidgets('can retry a failed detail request for the same bill', (
    tester,
  ) async {
    final repo = _repo()..getScript.queue.add(const ApiFailure.network());
    await _open(tester, repo);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(errorMessage('NETWORK_ERROR')), findsOneWidget);
    expect(find.text('Rp970.000'), findsNothing);

    await tapVisible(tester, find.text('Coba lagi'));

    expect(repo.calls.where((call) => call == 'get:$_id'), hasLength(2));
    expect(find.text('Rp970.000'), findsOneWidget);
  });

  testWidgets('shows an error for a bill that no longer exists', (
    tester,
  ) async {
    await _open(tester, FakeRentBillRepository());

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text(errorMessage('RENT_BILL_NOT_FOUND')), findsOneWidget);
    expect(find.text(_transfer), findsNothing);
  });

  group('accessibility', () {
    for (final (name, status) in [
      ('unpaid', PaymentStatus.unpaid),
      ('awaiting verification', PaymentStatus.awaitingVerification),
      ('paid', PaymentStatus.paid),
      ('rejected', PaymentStatus.rejected),
    ]) {
      testWidgets('meets guidelines for a $name bill', (tester) async {
        await _open(tester, _repo(status: status));
        expect(find.text('Rp970.000'), findsOneWidget);
        await expectMeetsA11yGuidelines(tester);
      });

      testWidgets('a $name bill fits at large text size', (tester) async {
        await _open(tester, _repo(status: status), largeText: true);
        expect(find.text('Rp970.000'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the error meets accessibility guidelines', (tester) async {
      await _open(
        tester,
        _repo()..getScript.always = const ApiFailure.network(),
      );
      expect(find.byType(ErrorView), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('the error fits at large text size', (tester) async {
      await _open(
        tester,
        _repo()..getScript.always = const ApiFailure.network(),
        largeText: true,
      );
      expect(find.byType(ErrorView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
