//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;


class InstallmentRequestsApi {
  InstallmentRequestsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Approve Installment Request
  ///
  /// Approve the pending proposal and activate its schedule.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestVersion] installmentRequestVersion (required):
  Future<Response> approveInstallmentRequestWithHttpInfo(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-requests/{requestId}/approval'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{requestId}', requestId);

    // ignore: prefer_final_locals
    Object? postBody = installmentRequestVersion;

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

  /// Approve Installment Request
  ///
  /// Approve the pending proposal and activate its schedule.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestVersion] installmentRequestVersion (required):
  Future<InstallmentRequest?> approveInstallmentRequest(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion,) async {
    final response = await approveInstallmentRequestWithHttpInfo(rentBillId, requestId, installmentRequestVersion,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequest',) as InstallmentRequest;
    
    }
    return null;
  }

  /// Create Installment Request
  ///
  /// Propose a schedule for an outstanding bill.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [InstallmentScheduleInput] installmentScheduleInput (required):
  Future<Response> createInstallmentRequestWithHttpInfo(String rentBillId, InstallmentScheduleInput installmentScheduleInput,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-requests'
      .replaceAll('{rentBillId}', rentBillId);

    // ignore: prefer_final_locals
    Object? postBody = installmentScheduleInput;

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

  /// Create Installment Request
  ///
  /// Propose a schedule for an outstanding bill.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [InstallmentScheduleInput] installmentScheduleInput (required):
  Future<InstallmentRequest?> createInstallmentRequest(String rentBillId, InstallmentScheduleInput installmentScheduleInput,) async {
    final response = await createInstallmentRequestWithHttpInfo(rentBillId, installmentScheduleInput,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequest',) as InstallmentRequest;
    
    }
    return null;
  }

  /// Decline Installment Request
  ///
  /// Decline the pending proposal.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestVersion] installmentRequestVersion (required):
  Future<Response> declineInstallmentRequestWithHttpInfo(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-requests/{requestId}/decline'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{requestId}', requestId);

    // ignore: prefer_final_locals
    Object? postBody = installmentRequestVersion;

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

  /// Decline Installment Request
  ///
  /// Decline the pending proposal.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestVersion] installmentRequestVersion (required):
  Future<InstallmentRequest?> declineInstallmentRequest(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion,) async {
    final response = await declineInstallmentRequestWithHttpInfo(rentBillId, requestId, installmentRequestVersion,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequest',) as InstallmentRequest;
    
    }
    return null;
  }

  /// List Bill Installment Requests
  ///
  /// List all proposals for a visible bill.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  Future<Response> listBillInstallmentRequestsWithHttpInfo(String rentBillId,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-requests'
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

  /// List Bill Installment Requests
  ///
  /// List all proposals for a visible bill.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  Future<InstallmentRequestList?> listBillInstallmentRequests(String rentBillId,) async {
    final response = await listBillInstallmentRequestsWithHttpInfo(rentBillId,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequestList',) as InstallmentRequestList;
    
    }
    return null;
  }

  /// List Pending Installment Requests
  ///
  /// List pending proposals on properties the caller manages.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listPendingInstallmentRequestsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/installment-requests';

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

  /// List Pending Installment Requests
  ///
  /// List pending proposals on properties the caller manages.
  Future<InstallmentRequestList?> listPendingInstallmentRequests() async {
    final response = await listPendingInstallmentRequestsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequestList',) as InstallmentRequestList;
    
    }
    return null;
  }

  /// Replace Installment Request
  ///
  /// Replace the current pending schedule while keeping its history.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestReplacement] installmentRequestReplacement (required):
  Future<Response> replaceInstallmentRequestWithHttpInfo(String rentBillId, String requestId, InstallmentRequestReplacement installmentRequestReplacement,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-requests/{requestId}'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{requestId}', requestId);

    // ignore: prefer_final_locals
    Object? postBody = installmentRequestReplacement;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Replace Installment Request
  ///
  /// Replace the current pending schedule while keeping its history.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestReplacement] installmentRequestReplacement (required):
  Future<InstallmentRequest?> replaceInstallmentRequest(String rentBillId, String requestId, InstallmentRequestReplacement installmentRequestReplacement,) async {
    final response = await replaceInstallmentRequestWithHttpInfo(rentBillId, requestId, installmentRequestReplacement,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequest',) as InstallmentRequest;
    
    }
    return null;
  }

  /// Withdraw Installment Request
  ///
  /// Withdraw the Tenant's pending proposal.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestVersion] installmentRequestVersion (required):
  Future<Response> withdrawInstallmentRequestWithHttpInfo(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion,) async {
    // ignore: prefer_const_declarations
    final path = r'/rent-bills/{rentBillId}/installment-requests/{requestId}/withdrawal'
      .replaceAll('{rentBillId}', rentBillId)
      .replaceAll('{requestId}', requestId);

    // ignore: prefer_final_locals
    Object? postBody = installmentRequestVersion;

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

  /// Withdraw Installment Request
  ///
  /// Withdraw the Tenant's pending proposal.
  ///
  /// Parameters:
  ///
  /// * [String] rentBillId (required):
  ///
  /// * [String] requestId (required):
  ///
  /// * [InstallmentRequestVersion] installmentRequestVersion (required):
  Future<InstallmentRequest?> withdrawInstallmentRequest(String rentBillId, String requestId, InstallmentRequestVersion installmentRequestVersion,) async {
    final response = await withdrawInstallmentRequestWithHttpInfo(rentBillId, requestId, installmentRequestVersion,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InstallmentRequest',) as InstallmentRequest;
    
    }
    return null;
  }
}
