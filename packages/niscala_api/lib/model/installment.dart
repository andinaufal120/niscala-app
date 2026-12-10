//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class Installment {
  /// Returns a new [Installment] instance.
  Installment({
    required this.amount,
    required this.dueDate,
  });

  /// In whole rupiah.
  int amount;

  DateTime dueDate;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Installment &&
    other.amount == amount &&
    other.dueDate == dueDate;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amount.hashCode) +
    (dueDate.hashCode);

  @override
  String toString() => 'Installment[amount=$amount, dueDate=$dueDate]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount'] = this.amount;
      json[r'dueDate'] = _dateFormatter.format(this.dueDate.toUtc());
    return json;
  }

  /// Returns a new [Installment] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Installment? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Installment[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Installment[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Installment(
        amount: mapValueOfType<int>(json, r'amount')!,
        dueDate: mapDateTime(json, r'dueDate', r'')!,
      );
    }
    return null;
  }

  static List<Installment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Installment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Installment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Installment> mapFromJson(dynamic json) {
    final map = <String, Installment>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Installment.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Installment-objects as value to a dart map
  static Map<String, List<Installment>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Installment>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Installment.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount',
    'dueDate',
  };
}

