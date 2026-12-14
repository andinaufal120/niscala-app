# niscala_api.model.Manager

## Load the model package
```dart
import 'package:niscala_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**accountStatus** | [**ManagerAccountStatus**](ManagerAccountStatus.md) |  | 
**email** | **String** |  | [optional] 
**id** | **String** |  | 
**invitation** | [**ManagerInvitation**](ManagerInvitation.md) |  | [optional] 
**name** | **String** |  | 
**nickname** | **String** |  | [optional] 
**phone** | **String** | Indonesian mobile number; input accepts 08, 628 or +628 followed by 8 to 11 digits after removing spaces and dashes; returned as digits starting with 08. | 
**properties** | [**List<ManagerProperty>**](ManagerProperty.md) |  | [default to const []]
**version** | **int** | Rises by one with every edit. Send it back in the If-Match header, as a quoted number such as \"3\", to refuse an edit made on stale data. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


