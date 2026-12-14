//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentRequestContext {
  /// Returns a new [InstallmentRequestContext] instance.
  InstallmentRequestContext({
    required this.propertyName,
    required this.roomNumber,
    required this.tenantName,
  });

  String propertyName;

  String roomNumber;

  String tenantName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentRequestContext &&
    other.propertyName == propertyName &&
    other.roomNumber == roomNumber &&
    other.tenantName == tenantName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (propertyName.hashCode) +
    (roomNumber.hashCode) +
    (tenantName.hashCode);

  @override
  String toString() => 'InstallmentRequestContext[propertyName=$propertyName, roomNumber=$roomNumber, tenantName=$tenantName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'propertyName'] = this.propertyName;
      json[r'roomNumber'] = this.roomNumber;
      json[r'tenantName'] = this.tenantName;
    return json;
  }

  /// Returns a new [InstallmentRequestContext] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentRequestContext? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentRequestContext[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentRequestContext[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentRequestContext(
        propertyName: mapValueOfType<String>(json, r'propertyName')!,
        roomNumber: mapValueOfType<String>(json, r'roomNumber')!,
        tenantName: mapValueOfType<String>(json, r'tenantName')!,
      );
    }
    return null;
  }

  static List<InstallmentRequestContext> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentRequestContext>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentRequestContext.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentRequestContext> mapFromJson(dynamic json) {
    final map = <String, InstallmentRequestContext>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentRequestContext.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentRequestContext-objects as value to a dart map
  static Map<String, List<InstallmentRequestContext>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentRequestContext>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentRequestContext.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'propertyName',
    'roomNumber',
    'tenantName',
  };
}

