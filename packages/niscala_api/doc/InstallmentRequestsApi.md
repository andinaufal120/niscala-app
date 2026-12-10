# niscala_api.api.InstallmentRequestsApi

## Load the API package
```dart
import 'package:niscala_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**approveInstallmentRequest**](InstallmentRequestsApi.md#approveinstallmentrequest) | **POST** /rent-bills/{rentBillId}/installment-requests/{requestId}/approval | Approve Installment Request
[**createInstallmentRequest**](InstallmentRequestsApi.md#createinstallmentrequest) | **POST** /rent-bills/{rentBillId}/installment-requests | Create Installment Request
[**declineInstallmentRequest**](InstallmentRequestsApi.md#declineinstallmentrequest) | **POST** /rent-bills/{rentBillId}/installment-requests/{requestId}/decline | Decline Installment Request
[**listBillInstallmentRequests**](InstallmentRequestsApi.md#listbillinstallmentrequests) | **GET** /rent-bills/{rentBillId}/installment-requests | List Bill Installment Requests
[**listPendingInstallmentRequests**](InstallmentRequestsApi.md#listpendinginstallmentrequests) | **GET** /installment-requests | List Pending Installment Requests
[**replaceInstallmentRequest**](InstallmentRequestsApi.md#replaceinstallmentrequest) | **PUT** /rent-bills/{rentBillId}/installment-requests/{requestId} | Replace Installment Request
[**withdrawInstallmentRequest**](InstallmentRequestsApi.md#withdrawinstallmentrequest) | **POST** /rent-bills/{rentBillId}/installment-requests/{requestId}/withdrawal | Withdraw Installment Request


# **approveInstallmentRequest**
> InstallmentRequest approveInstallmentRequest(rentBillId, requestId, installmentRequestVersion)

Approve Installment Request

Approve the pending proposal and activate its schedule.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final requestId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final installmentRequestVersion = InstallmentRequestVersion(); // InstallmentRequestVersion | 

try {
    final result = api_instance.approveInstallmentRequest(rentBillId, requestId, installmentRequestVersion);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->approveInstallmentRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **requestId** | **String**|  | 
 **installmentRequestVersion** | [**InstallmentRequestVersion**](InstallmentRequestVersion.md)|  | 

### Return type

[**InstallmentRequest**](InstallmentRequest.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createInstallmentRequest**
> InstallmentRequest createInstallmentRequest(rentBillId, installmentScheduleInput)

Create Installment Request

Propose a schedule for an outstanding bill.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final installmentScheduleInput = InstallmentScheduleInput(); // InstallmentScheduleInput | 

try {
    final result = api_instance.createInstallmentRequest(rentBillId, installmentScheduleInput);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->createInstallmentRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **installmentScheduleInput** | [**InstallmentScheduleInput**](InstallmentScheduleInput.md)|  | 

### Return type

[**InstallmentRequest**](InstallmentRequest.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **declineInstallmentRequest**
> InstallmentRequest declineInstallmentRequest(rentBillId, requestId, installmentRequestVersion)

Decline Installment Request

Decline the pending proposal.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final requestId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final installmentRequestVersion = InstallmentRequestVersion(); // InstallmentRequestVersion | 

try {
    final result = api_instance.declineInstallmentRequest(rentBillId, requestId, installmentRequestVersion);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->declineInstallmentRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **requestId** | **String**|  | 
 **installmentRequestVersion** | [**InstallmentRequestVersion**](InstallmentRequestVersion.md)|  | 

### Return type

[**InstallmentRequest**](InstallmentRequest.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBillInstallmentRequests**
> InstallmentRequestList listBillInstallmentRequests(rentBillId)

List Bill Installment Requests

List all proposals for a visible bill.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listBillInstallmentRequests(rentBillId);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->listBillInstallmentRequests: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 

### Return type

[**InstallmentRequestList**](InstallmentRequestList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPendingInstallmentRequests**
> InstallmentRequestList listPendingInstallmentRequests()

List Pending Installment Requests

List pending proposals on properties the caller manages.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();

try {
    final result = api_instance.listPendingInstallmentRequests();
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->listPendingInstallmentRequests: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**InstallmentRequestList**](InstallmentRequestList.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **replaceInstallmentRequest**
> InstallmentRequest replaceInstallmentRequest(rentBillId, requestId, installmentRequestReplacement)

Replace Installment Request

Replace the current pending schedule while keeping its history.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final requestId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final installmentRequestReplacement = InstallmentRequestReplacement(); // InstallmentRequestReplacement | 

try {
    final result = api_instance.replaceInstallmentRequest(rentBillId, requestId, installmentRequestReplacement);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->replaceInstallmentRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **requestId** | **String**|  | 
 **installmentRequestReplacement** | [**InstallmentRequestReplacement**](InstallmentRequestReplacement.md)|  | 

### Return type

[**InstallmentRequest**](InstallmentRequest.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **withdrawInstallmentRequest**
> InstallmentRequest withdrawInstallmentRequest(rentBillId, requestId, installmentRequestVersion)

Withdraw Installment Request

Withdraw the Tenant's pending proposal.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentRequestsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final requestId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final installmentRequestVersion = InstallmentRequestVersion(); // InstallmentRequestVersion | 

try {
    final result = api_instance.withdrawInstallmentRequest(rentBillId, requestId, installmentRequestVersion);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentRequestsApi->withdrawInstallmentRequest: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **requestId** | **String**|  | 
 **installmentRequestVersion** | [**InstallmentRequestVersion**](InstallmentRequestVersion.md)|  | 

### Return type

[**InstallmentRequest**](InstallmentRequest.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

