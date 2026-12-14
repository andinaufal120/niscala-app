# niscala_api.model.ManagerInput

## Load the model package
```dart
import 'package:niscala_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**name** | **String** |  | 
**nickname** | **String** |  | [optional] 
**phone** | **String** | Indonesian mobile number; input accepts 08, 628 or +628 followed by 8 to 11 digits after removing spaces and dashes; returned as digits starting with 08. | 
**propertyIds** | **List<String>** | Properties of the Owner the Manager may access; at least one, no duplicates. | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


