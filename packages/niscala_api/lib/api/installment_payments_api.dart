//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;


class InstallmentPaymentsApi {
  InstallmentPaymentsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Get Installment Plan
  ///
  /// Return the approved schedule, balances and individual payment entries.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  Future<Response> getInstallmentPlanWithHttpInfo(String rentBillId,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-plan'
      .replaceAll('{rentBillId}', rentBillId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Installment Plan
  ///
  /// Return the approved schedule, balances and individual payment entries.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  Future<InstallmentPlan?> getInstallmentPlan(String rentBillId,) async {
    final response = await getInstallmentPlanWithHttpInfo(rentBillId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentPlan',) as InstallmentPlan;
    
    }
    return null;
  }

  /// Get Installment Receipt
  ///
  /// Return the proof of a single transfer.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  Future<Response> getInstallmentReceiptWithHttpInfo(String rentBillId, String paymentId,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-payments/{paymentId}/receipt'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{paymentId}', paymentId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Installment Receipt
  ///
  /// Return the proof of a single transfer.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  Future<void> getInstallmentReceipt(String rentBillId, String paymentId,) async {
    final response = await getInstallmentReceiptWithHttpInfo(rentBillId, paymentId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Record Installment Cash
  ///
  /// Record cash and apply it to the earliest unpaid amounts.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [InstallmentCashInput] installmentCashInput (required):
  Future<Response> recordInstallmentCashWithHttpInfo(String rentBillId, InstallmentCashInput installmentCashInput,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-payments/cash'
      .replaceAll('{rentBillId}', rentBillId);

    // ignore: prefer_final_locals
    Object? postBody = installmentCashInput;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Record Installment Cash
  ///
  /// Record cash and apply it to the earliest unpaid amounts.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [InstallmentCashInput] installmentCashInput (required):
  Future<InstallmentPayment?> recordInstallmentCash(String rentBillId, InstallmentCashInput installmentCashInput,) async {
    final response = await recordInstallmentCashWithHttpInfo(rentBillId, installmentCashInput,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentPayment',) as InstallmentPayment;
    
    }
    return null;
  }

  /// Reject Installment Receipt
  ///
  /// Reject one receipt with a reason without crediting the transfer.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  ///
  /// * [ReceiptRejectionInput] receiptRejectionInput (required):
  Future<Response> rejectInstallmentReceiptWithHttpInfo(String rentBillId, String paymentId, ReceiptRejectionInput receiptRejectionInput,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-payments/{paymentId}/rejection'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{paymentId}', paymentId);

    // ignore: prefer_final_locals
    Object? postBody = receiptRejectionInput;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Reject Installment Receipt
  ///
  /// Reject one receipt with a reason without crediting the transfer.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  ///
  /// * [ReceiptRejectionInput] receiptRejectionInput (required):
  Future<InstallmentPayment?> rejectInstallmentReceipt(String rentBillId, String paymentId, ReceiptRejectionInput receiptRejectionInput,) async {
    final response = await rejectInstallmentReceiptWithHttpInfo(rentBillId, paymentId, receiptRejectionInput,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentPayment',) as InstallmentPayment;
    
    }
    return null;
  }

  /// Upload Installment Receipt
  ///
  /// Upload a receipt with the transfer amount, pending management review.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [int] amount (required):
  ///   In rupiah.
  ///
  /// * [MultipartFile] file (required):
  Future<Response> uploadInstallmentReceiptWithHttpInfo(String rentBillId, int amount, MultipartFile file,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-payments/receipts'
      .replaceAll('{rentBillId}', rentBillId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['multipart/form-data'];

    bool hasFields = false;
    final mp = MultipartRequest('POST', Uri.parse(path));
    if (amount != null) {
      hasFields = true;
      mp.fields[r'amount'] = parameterToString(amount);
    }
    if (file != null) {
      hasFields = true;
      mp.fields[r'file'] = file.field;
      mp.files.add(file);
    }
    if (hasFields) {
      postBody = mp;
    }

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Upload Installment Receipt
  ///
  /// Upload a receipt with the transfer amount, pending management review.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [int] amount (required):
  ///   In rupiah.
  ///
  /// * [MultipartFile] file (required):
  Future<InstallmentPayment?> uploadInstallmentReceipt(String rentBillId, int amount, MultipartFile file,) async {
    final response = await uploadInstallmentReceiptWithHttpInfo(rentBillId, amount, file,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentPayment',) as InstallmentPayment;
    
    }
    return null;
  }

  /// Verify Installment Receipt
  ///
  /// Credit a transfer after verifying its receipt.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  Future<Response> verifyInstallmentReceiptWithHttpInfo(String rentBillId, String paymentId,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-payments/{paymentId}/verification'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{paymentId}', paymentId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Verify Installment Receipt
  ///
  /// Credit a transfer after verifying its receipt.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  Future<InstallmentPayment?> verifyInstallmentReceipt(String rentBillId, String paymentId,) async {
    final response = await verifyInstallmentReceiptWithHttpInfo(rentBillId, paymentId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentPayment',) as InstallmentPayment;
    
    }
    return null;
  }

  /// Void Installment Payment
  ///
  /// Reverse recorded credit while retaining the entry and void reason.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  ///
  /// * [ReceiptRejectionInput] receiptRejectionInput (required):
  Future<Response> voidInstallmentPaymentWithHttpInfo(String rentBillId, String paymentId, ReceiptRejectionInput receiptRejectionInput,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-payments/{paymentId}/void'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{paymentId}', paymentId);

    // ignore: prefer_final_locals
    Object? postBody = receiptRejectionInput;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Void Installment Payment
  ///
  /// Reverse recorded credit while retaining the entry and void reason.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] paymentId (required):
  ///
  /// * [ReceiptRejectionInput] receiptRejectionInput (required):
  Future<InstallmentPayment?> voidInstallmentPayment(String rentBillId, String paymentId, ReceiptRejectionInput receiptRejectionInput,) async {
    final response = await voidInstallmentPaymentWithHttpInfo(rentBillId, paymentId, receiptRejectionInput,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentPayment',) as InstallmentPayment;
    
    }
    return null;
  }
}
