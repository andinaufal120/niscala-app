import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:niscala/core/api/api_failure_mapper.dart';
import 'package:niscala/core/api/api_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala_api/api.dart';

abstract interface class InstallmentRepository {
  Future<InstallmentRequestList> requests(String billId);
  Future<InstallmentRequestList> pendingRequests();
  Future<InstallmentPlan> plan(String billId);
  Future<InstallmentRequest> propose(
    String billId,
    List<Installment> installments,
  );
  Future<InstallmentRequest> replace(
    String billId,
    String requestId,
    int version,
    List<Installment> installments,
  );
  Future<InstallmentRequest> withdraw(
    String billId,
    String requestId,
    int version,
  );
  Future<InstallmentRequest> decide(
    String billId,
    String requestId,
    int version, {
    required bool approve,
  });
  Future<void> upload(
    String billId,
    int amount,
    String filename,
    Uint8List bytes,
  );
  Future<Uint8List> receipt(String billId, String paymentId);
  Future<void> cash(String billId, int amount, DateTime date);
  Future<void> verify(String billId, String paymentId);
  Future<void> reject(String billId, String paymentId, String reason);
  Future<void> voidPayment(String billId, String paymentId, String reason);
  Future<bool> reviewPermission(String managerId, String propertyId);
  Future<void> setReviewPermission(
    String managerId,
    String propertyId, {
    required bool canDecide,
  });
}

final installmentRepositoryProvider = Provider<InstallmentRepository>(
  (ref) => ApiInstallmentRepository(ref.watch(apiClientProvider)),
);

final installmentRequestsProvider = FutureProvider.autoDispose
    .family<InstallmentRequestList, String>(
      (ref, billId) =>
          ref.watch(installmentRepositoryProvider).requests(billId),
      retry: (_, _) => null,
    );

final pendingInstallmentRequestsProvider =
    FutureProvider.autoDispose<InstallmentRequestList>(
      (ref) => ref.watch(installmentRepositoryProvider).pendingRequests(),
      retry: (_, _) => null,
    );

final installmentPlanProvider = FutureProvider.autoDispose
    .family<InstallmentPlan, String>(
      (ref, billId) => ref.watch(installmentRepositoryProvider).plan(billId),
      retry: (_, _) => null,
    );

final installmentReviewPermissionProvider = FutureProvider.autoDispose
    .family<bool, (String, String)>(
      (ref, key) => ref
          .watch(installmentRepositoryProvider)
          .reviewPermission(key.$1, key.$2),
      retry: (_, _) => null,
    );

class ApiInstallmentRepository implements InstallmentRepository {
  ApiInstallmentRepository(ApiClient client)
    : _requests = InstallmentRequestsApi(client),
      _payments = InstallmentPaymentsApi(client),
      _managers = ManagersApi(client);

  final InstallmentRequestsApi _requests;
  final InstallmentPaymentsApi _payments;
  final ManagersApi _managers;

  @override
  Future<InstallmentRequestList> requests(String billId) => _guard(
    () async => (await _requests.listBillInstallmentRequests(billId))!,
  );

  @override
  Future<InstallmentRequestList> pendingRequests() =>
      _guard(() async => (await _requests.listPendingInstallmentRequests())!);

  @override
  Future<InstallmentPlan> plan(String billId) =>
      _guard(() async => (await _payments.getInstallmentPlan(billId))!);

  @override
  Future<InstallmentRequest> propose(
    String billId,
    List<Installment> installments,
  ) => _guard(
    () async => (await _requests.createInstallmentRequest(
      billId,
      InstallmentScheduleInput(
        installments: _calendarInstallments(installments),
      ),
    ))!,
  );

  @override
  Future<InstallmentRequest> replace(
    String billId,
    String requestId,
    int version,
    List<Installment> installments,
  ) => _guard(
    () async => (await _requests.replaceInstallmentRequest(
      billId,
      requestId,
      InstallmentRequestReplacement(
        version: version,
        installments: _calendarInstallments(installments),
      ),
    ))!,
  );

  @override
  Future<InstallmentRequest> withdraw(
    String billId,
    String requestId,
    int version,
  ) => _guard(
    () async => (await _requests.withdrawInstallmentRequest(
      billId,
      requestId,
      InstallmentRequestVersion(version: version),
    ))!,
  );

  @override
  Future<InstallmentRequest> decide(
    String billId,
    String requestId,
    int version, {
    required bool approve,
  }) => _guard(() async {
    final body = InstallmentRequestVersion(version: version);
    return (await (approve
        ? _requests.approveInstallmentRequest(billId, requestId, body)
        : _requests.declineInstallmentRequest(billId, requestId, body)))!;
  });

  @override
  Future<void> upload(
    String billId,
    int amount,
    String filename,
    Uint8List bytes,
  ) => _guard(() async {
    await _payments.uploadInstallmentReceipt(
      billId,
      amount,
      http.MultipartFile.fromBytes('file', bytes, filename: filename),
    );
  });

  @override
  Future<Uint8List> receipt(String billId, String paymentId) =>
      _guard(() async {
        final response = await _payments.getInstallmentReceiptWithHttpInfo(
          billId,
          paymentId,
        );
        if (response.statusCode >= 400) {
          throw ApiException(response.statusCode, response.body);
        }
        return response.bodyBytes;
      });

  @override
  Future<void> cash(String billId, int amount, DateTime date) =>
      _guard(() async {
        await _payments.recordInstallmentCash(
          billId,
          InstallmentCashInput(amount: amount, receivedOn: _calendarDate(date)),
        );
      });

  @override
  Future<void> verify(String billId, String paymentId) => _guard(() async {
    await _payments.verifyInstallmentReceipt(billId, paymentId);
  });

  @override
  Future<void> reject(String billId, String paymentId, String reason) =>
      _guard(() async {
        await _payments.rejectInstallmentReceipt(
          billId,
          paymentId,
          ReceiptRejectionInput(reason: reason),
        );
      });

  @override
  Future<void> voidPayment(String billId, String paymentId, String reason) =>
      _guard(() async {
        await _payments.voidInstallmentPayment(
          billId,
          paymentId,
          ReceiptRejectionInput(reason: reason),
        );
      });

  @override
  Future<bool> reviewPermission(String managerId, String propertyId) =>
      _guard(() async {
        return (await _managers.getInstallmentReviewPermission(
          managerId,
          propertyId,
        ))!.canDecide;
      });

  @override
  Future<void> setReviewPermission(
    String managerId,
    String propertyId, {
    required bool canDecide,
  }) => _guard(() async {
    await _managers.updateInstallmentReviewPermission(
      managerId,
      propertyId,
      InstallmentReviewPermission(canDecide: canDecide),
    );
  });

  static List<Installment> _calendarInstallments(
    List<Installment> installments,
  ) => [
    for (final installment in installments)
      Installment(
        amount: installment.amount,
        dueDate: _calendarDate(installment.dueDate),
      ),
  ];

  // The generated client serializes dates in UTC. Preserve the selected day.
  static DateTime _calendarDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (error) {
      throw toApiFailure(error);
    }
  }
}
