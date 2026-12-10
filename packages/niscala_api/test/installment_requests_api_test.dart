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


/// tests for InstallmentRequestsApi
void main() {
  // final instance = InstallmentRequestsApi();

  group('tests for InstallmentRequestsApi', () {
    // Approve Installment Request
    //
    // Approve the pending proposal and activate its schedule.
    //
    //Future<InstallmentRequest> approveInstallmentRequest(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion) async
    test('test approveInstallmentRequest', () async {
      // TODO
    });

    // Create Installment Request
    //
    // Propose a schedule for an outstanding bill.
    //
    //Future<InstallmentRequest> createInstallmentRequest(String rentBillId, InstallmentScheduleInput installmentScheduleInput) async
    test('test createInstallmentRequest', () async {
      // TODO
    });

    // Decline Installment Request
    //
    // Decline the pending proposal.
    //
    //Future<InstallmentRequest> declineInstallmentRequest(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion) async
    test('test declineInstallmentRequest', () async {
      // TODO
    });

    // List Bill Installment Requests
    //
    // List all proposals for a visible bill.
    //
    //Future<InstallmentRequestList> listBillInstallmentRequests(String rentBillId) async
    test('test listBillInstallmentRequests', () async {
      // TODO
    });

    // List Pending Installment Requests
    //
    // List pending proposals on properties the caller manages.
    //
    //Future<InstallmentRequestList> listPendingInstallmentRequests() async
    test('test listPendingInstallmentRequests', () async {
      // TODO
    });

    // Replace Installment Request
    //
    // Replace the current pending schedule while keeping its history.
    //
    //Future<InstallmentRequest> replaceInstallmentRequest(String rentBillId, String requestId, InstallmentRequestReplacement installmentRequestReplacement) async
    test('test replaceInstallmentRequest', () async {
      // TODO
    });

    // Withdraw Installment Request
    //
    // Withdraw the Tenant's pending proposal.
    //
    //Future<InstallmentRequest> withdrawInstallmentRequest(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion) async
    test('test withdrawInstallmentRequest', () async {
      // TODO
    });

  });
}
