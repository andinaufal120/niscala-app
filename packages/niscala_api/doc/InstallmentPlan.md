# niscala_api.model.InstallmentPlan

## Load the model package
```dart
import 'package:niscala_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**canRecordCash** | **bool** |  | 
**canUploadReceipt** | **bool** |  | 
**installments** | [**List<InstallmentBalance>**](InstallmentBalance.md) |  | [default to const []]
**nextDueDate** | [**DateTime**](DateTime.md) |  | [optional] 
**overdueAmount** | **int** | Past-due unpaid balance, in rupiah. | 
**paidAmount** | **int** | Recorded credit, in rupiah. | 
**payments** | [**List<InstallmentPayment>**](InstallmentPayment.md) |  | [default to const []]
**remainingAmount** | **int** | Unpaid balance, in rupiah. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


