//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentReviewPermission {
  /// Returns a new [InstallmentReviewPermission] instance.
  InstallmentReviewPermission({
    required this.canDecide,
  });

  bool canDecide;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentReviewPermission &&
    other.canDecide == canDecide;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (canDecide.hashCode);

  @override
  String toString() => 'InstallmentReviewPermission[canDecide=$canDecide]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'canDecide'] = this.canDecide;
    return json;
  }

  /// Returns a new [InstallmentReviewPermission] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentReviewPermission? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentReviewPermission[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentReviewPermission[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentReviewPermission(
        canDecide: mapValueOfType<bool>(json, r'canDecide')!,
      );
    }
    return null;
  }

  static List<InstallmentReviewPermission> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentReviewPermission>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentReviewPermission.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentReviewPermission> mapFromJson(dynamic json) {
    final map = <String, InstallmentReviewPermission>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentReviewPermission.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentReviewPermission-objects as value to a dart map
  static Map<String, List<InstallmentReviewPermission>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentReviewPermission>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentReviewPermission.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'canDecide',
  };
}

