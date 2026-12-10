# niscala_api.api.InstallmentPaymentsApi

## Load the API package
```dart
import 'package:niscala_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getInstallmentPlan**](InstallmentPaymentsApi.md#getinstallmentplan) | **GET** /rent-bills/{rentBillId}/installment-plan | Get Installment Plan
[**getInstallmentReceipt**](InstallmentPaymentsApi.md#getinstallmentreceipt) | **GET** /rent-bills/{rentBillId}/installment-payments/{paymentId}/receipt | Get Installment Receipt
[**recordInstallmentCash**](InstallmentPaymentsApi.md#recordinstallmentcash) | **POST** /rent-bills/{rentBillId}/installment-payments/cash | Record Installment Cash
[**rejectInstallmentReceipt**](InstallmentPaymentsApi.md#rejectinstallmentreceipt) | **POST** /rent-bills/{rentBillId}/installment-payments/{paymentId}/rejection | Reject Installment Receipt
[**uploadInstallmentReceipt**](InstallmentPaymentsApi.md#uploadinstallmentreceipt) | **POST** /rent-bills/{rentBillId}/installment-payments/receipts | Upload Installment Receipt
[**verifyInstallmentReceipt**](InstallmentPaymentsApi.md#verifyinstallmentreceipt) | **POST** /rent-bills/{rentBillId}/installment-payments/{paymentId}/verification | Verify Installment Receipt
[**voidInstallmentPayment**](InstallmentPaymentsApi.md#voidinstallmentpayment) | **POST** /rent-bills/{rentBillId}/installment-payments/{paymentId}/void | Void Installment Payment


# **getInstallmentPlan**
> InstallmentPlan getInstallmentPlan(rentBillId)

Get Installment Plan

Return the approved schedule, balances and individual payment entries.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getInstallmentPlan(rentBillId);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->getInstallmentPlan: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 

### Return type

[**InstallmentPlan**](InstallmentPlan.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getInstallmentReceipt**
> getInstallmentReceipt(rentBillId, paymentId)

Get Installment Receipt

Return the proof of a single transfer.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final paymentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api_instance.getInstallmentReceipt(rentBillId, paymentId);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->getInstallmentReceipt: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **paymentId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, image/png, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **recordInstallmentCash**
> InstallmentPayment recordInstallmentCash(rentBillId, installmentCashInput)

Record Installment Cash

Record cash and apply it to the earliest unpaid amounts.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final installmentCashInput = InstallmentCashInput(); // InstallmentCashInput | 

try {
    final result = api_instance.recordInstallmentCash(rentBillId, installmentCashInput);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->recordInstallmentCash: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **installmentCashInput** | [**InstallmentCashInput**](InstallmentCashInput.md)|  | 

### Return type

[**InstallmentPayment**](InstallmentPayment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rejectInstallmentReceipt**
> InstallmentPayment rejectInstallmentReceipt(rentBillId, paymentId, receiptRejectionInput)

Reject Installment Receipt

Reject one receipt with a reason without crediting the transfer.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final paymentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final receiptRejectionInput = ReceiptRejectionInput(); // ReceiptRejectionInput | 

try {
    final result = api_instance.rejectInstallmentReceipt(rentBillId, paymentId, receiptRejectionInput);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->rejectInstallmentReceipt: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **paymentId** | **String**|  | 
 **receiptRejectionInput** | [**ReceiptRejectionInput**](ReceiptRejectionInput.md)|  | 

### Return type

[**InstallmentPayment**](InstallmentPayment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **uploadInstallmentReceipt**
> InstallmentPayment uploadInstallmentReceipt(rentBillId, amount, file)

Upload Installment Receipt

Upload a receipt with the transfer amount, pending management review.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final amount = 56; // int | In rupiah.
final file = BINARY_DATA_HERE; // MultipartFile | 

try {
    final result = api_instance.uploadInstallmentReceipt(rentBillId, amount, file);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->uploadInstallmentReceipt: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **amount** | **int**| In rupiah. | 
 **file** | **MultipartFile**|  | 

### Return type

[**InstallmentPayment**](InstallmentPayment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyInstallmentReceipt**
> InstallmentPayment verifyInstallmentReceipt(rentBillId, paymentId)

Verify Installment Receipt

Credit a transfer after verifying its receipt.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final paymentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.verifyInstallmentReceipt(rentBillId, paymentId);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->verifyInstallmentReceipt: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **paymentId** | **String**|  | 

### Return type

[**InstallmentPayment**](InstallmentPayment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **voidInstallmentPayment**
> InstallmentPayment voidInstallmentPayment(rentBillId, paymentId, receiptRejectionInput)

Void Installment Payment

Reverse recorded credit while retaining the entry and void reason.

### Example
```dart
import 'package:niscala_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearerAuth
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearerAuth').setAccessToken(yourTokenGeneratorFunction);

final api_instance = InstallmentPaymentsApi();
final rentBillId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final paymentId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final receiptRejectionInput = ReceiptRejectionInput(); // ReceiptRejectionInput | 

try {
    final result = api_instance.voidInstallmentPayment(rentBillId, paymentId, receiptRejectionInput);
    print(result);
} catch (e) {
    print('Exception when calling InstallmentPaymentsApi->voidInstallmentPayment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **rentBillId** | **String**|  | 
 **paymentId** | **String**|  | 
 **receiptRejectionInput** | [**ReceiptRejectionInput**](ReceiptRejectionInput.md)|  | 

### Return type

[**InstallmentPayment**](InstallmentPayment.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

