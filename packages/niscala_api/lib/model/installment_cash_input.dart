//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentCashInput {
  /// Returns a new [InstallmentCashInput] instance.
  InstallmentCashInput({
    required this.amount,
    required this.receivedOn,
  });

  /// In rupiah.
  ///
  /// Maximum value: 2147483647
  int amount;

  /// Not after today.
  DateTime receivedOn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentCashInput &&
    other.amount == amount &&
    other.receivedOn == receivedOn;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amount.hashCode) +
    (receivedOn.hashCode);

  @override
  String toString() => 'InstallmentCashInput[amount=$amount, receivedOn=$receivedOn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount'] = this.amount;
      json[r'receivedOn'] = _dateFormatter.format(this.receivedOn.toUtc());
    return json;
  }

  /// Returns a new [InstallmentCashInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentCashInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentCashInput[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentCashInput[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentCashInput(
        amount: mapValueOfType<int>(json, r'amount')!,
        receivedOn: mapDateTime(json, r'receivedOn', r'')!,
      );
    }
    return null;
  }

  static List<InstallmentCashInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentCashInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentCashInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentCashInput> mapFromJson(dynamic json) {
    final map = <String, InstallmentCashInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentCashInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentCashInput-objects as value to a dart map
  static Map<String, List<InstallmentCashInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentCashInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentCashInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount',
    'receivedOn',
  };
}

