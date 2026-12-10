//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentPlanSummary {
  /// Returns a new [InstallmentPlanSummary] instance.
  InstallmentPlanSummary({
    this.nextDueDate,
    required this.overdueAmount,
    required this.paidAmount,
    required this.remainingAmount,
  });

  DateTime? nextDueDate;

  /// Past-due unpaid balance, in rupiah.
  ///
  /// Minimum value: 0
  int overdueAmount;

  /// Recorded credit, in rupiah.
  ///
  /// Minimum value: 0
  int paidAmount;

  /// Unpaid balance, in rupiah.
  ///
  /// Minimum value: 0
  int remainingAmount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentPlanSummary &&
    other.nextDueDate == nextDueDate &&
    other.overdueAmount == overdueAmount &&
    other.paidAmount == paidAmount &&
    other.remainingAmount == remainingAmount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (nextDueDate == null ? 0 : nextDueDate!.hashCode) +
    (overdueAmount.hashCode) +
    (paidAmount.hashCode) +
    (remainingAmount.hashCode);

  @override
  String toString() => 'InstallmentPlanSummary[nextDueDate=$nextDueDate, overdueAmount=$overdueAmount, paidAmount=$paidAmount, remainingAmount=$remainingAmount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.nextDueDate != null) {
      json[r'nextDueDate'] = _dateFormatter.format(this.nextDueDate!.toUtc());
    } else {
      json[r'nextDueDate'] = null;
    }
      json[r'overdueAmount'] = this.overdueAmount;
      json[r'paidAmount'] = this.paidAmount;
      json[r'remainingAmount'] = this.remainingAmount;
    return json;
  }

  /// Returns a new [InstallmentPlanSummary] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentPlanSummary? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentPlanSummary[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentPlanSummary[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentPlanSummary(
        nextDueDate: mapDateTime(json, r'nextDueDate', r''),
        overdueAmount: mapValueOfType<int>(json, r'overdueAmount')!,
        paidAmount: mapValueOfType<int>(json, r'paidAmount')!,
        remainingAmount: mapValueOfType<int>(json, r'remainingAmount')!,
      );
    }
    return null;
  }

  static List<InstallmentPlanSummary> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentPlanSummary>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentPlanSummary.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentPlanSummary> mapFromJson(dynamic json) {
    final map = <String, InstallmentPlanSummary>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentPlanSummary.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentPlanSummary-objects as value to a dart map
  static Map<String, List<InstallmentPlanSummary>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentPlanSummary>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentPlanSummary.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'overdueAmount',
    'paidAmount',
    'remainingAmount',
  };
}

