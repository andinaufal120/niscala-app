//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentBalance {
  /// Returns a new [InstallmentBalance] instance.
  InstallmentBalance({
    required this.amount,
    required this.dueDate,
    required this.paidAmount,
    required this.remainingAmount,
  });

  int amount;

  DateTime dueDate;

  int paidAmount;

  int remainingAmount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentBalance &&
    other.amount == amount &&
    other.dueDate == dueDate &&
    other.paidAmount == paidAmount &&
    other.remainingAmount == remainingAmount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amount.hashCode) +
    (dueDate.hashCode) +
    (paidAmount.hashCode) +
    (remainingAmount.hashCode);

  @override
  String toString() => 'InstallmentBalance[amount=$amount, dueDate=$dueDate, paidAmount=$paidAmount, remainingAmount=$remainingAmount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount'] = this.amount;
      json[r'dueDate'] = _dateFormatter.format(this.dueDate.toUtc());
      json[r'paidAmount'] = this.paidAmount;
      json[r'remainingAmount'] = this.remainingAmount;
    return json;
  }

  /// Returns a new [InstallmentBalance] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentBalance? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentBalance[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentBalance[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentBalance(
        amount: mapValueOfType<int>(json, r'amount')!,
        dueDate: mapDateTime(json, r'dueDate', r'')!,
        paidAmount: mapValueOfType<int>(json, r'paidAmount')!,
        remainingAmount: mapValueOfType<int>(json, r'remainingAmount')!,
      );
    }
    return null;
  }

  static List<InstallmentBalance> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentBalance>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentBalance.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentBalance> mapFromJson(dynamic json) {
    final map = <String, InstallmentBalance>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentBalance.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentBalance-objects as value to a dart map
  static Map<String, List<InstallmentBalance>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentBalance>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentBalance.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount',
    'dueDate',
    'paidAmount',
    'remainingAmount',
  };
}

