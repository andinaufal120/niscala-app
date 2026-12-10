//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

import 'package:niscala_api/api.dart';
import 'package:test/test.dart';


/// tests for InstallmentPaymentsApi
void main() {
  // final instance = InstallmentPaymentsApi();

  group('tests for InstallmentPaymentsApi', () {
    // Get Installment Plan
    //
    // Return the approved schedule, balances and individual payment entries.
    //
    //Future<InstallmentPlan> getInstallmentPlan(String rentBillId) async
    test('test getInstallmentPlan', () async {
      // TODO
    });

    // Get Installment Receipt
    //
    // Return the proof of a single transfer.
    //
    //Future getInstallmentReceipt(String rentBillId, String paymentId) async
    test('test getInstallmentReceipt', () async {
      // TODO
    });

    // Record Installment Cash
    //
    // Record cash and apply it to the earliest unpaid amounts.
    //
    //Future<InstallmentPayment> recordInstallmentCash(String rentBillId, InstallmentCashInput installmentCashInput) async
    test('test recordInstallmentCash', () async {
      // TODO
    });

    // Reject Installment Receipt
    //
    // Reject one receipt with a reason without crediting the transfer.
    //
    //Future<InstallmentPayment> rejectInstallmentReceipt(String rentBillId, String paymentId, ReceiptRejectionInput receiptRejectionInput) async
    test('test rejectInstallmentReceipt', () async {
      // TODO
    });

    // Upload Installment Receipt
    //
    // Upload a receipt with the transfer amount, pending management review.
    //
    //Future<InstallmentPayment> uploadInstallmentReceipt(String rentBillId, int amount, MultipartFile file) async
    test('test uploadInstallmentReceipt', () async {
      // TODO
    });

    // Verify Installment Receipt
    //
    // Credit a transfer after verifying its receipt.
    //
    //Future<InstallmentPayment> verifyInstallmentReceipt(String rentBillId, String paymentId) async
    test('test verifyInstallmentReceipt', () async {
      // TODO
    });

    // Void Installment Payment
    //
    // Reverse recorded credit while retaining the entry and void reason.
    //
    //Future<InstallmentPayment> voidInstallmentPayment(String rentBillId, String paymentId, ReceiptRejectionInput receiptRejectionInput) async
    test('test voidInstallmentPayment', () async {
      // TODO
    });

  });
}
