//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentPlan {
  /// Returns a new [InstallmentPlan] instance.
  InstallmentPlan({
    required this.canRecordCash,
    required this.canUploadReceipt,
    this.installments = const [],
    this.nextDueDate,
    required this.overdueAmount,
    required this.paidAmount,
    this.payments = const [],
    required this.remainingAmount,
  });

  bool canRecordCash;

  bool canUploadReceipt;

  List<InstallmentBalance> installments;

  DateTime? nextDueDate;

  /// Past-due unpaid balance, in rupiah.
  ///
  /// Minimum value: 0
  int overdueAmount;

  /// Recorded credit, in rupiah.
  ///
  /// Minimum value: 0
  int paidAmount;

  List<InstallmentPayment> payments;

  /// Unpaid balance, in rupiah.
  ///
  /// Minimum value: 0
  int remainingAmount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentPlan &&
    other.canRecordCash == canRecordCash &&
    other.canUploadReceipt == canUploadReceipt &&
    _deepEquality.equals(other.installments, installments) &&
    other.nextDueDate == nextDueDate &&
    other.overdueAmount == overdueAmount &&
    other.paidAmount == paidAmount &&
    _deepEquality.equals(other.payments, payments) &&
    other.remainingAmount == remainingAmount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (canRecordCash.hashCode) +
    (canUploadReceipt.hashCode) +
    (installments.hashCode) +
    (nextDueDate == null ? 0 : nextDueDate!.hashCode) +
    (overdueAmount.hashCode) +
    (paidAmount.hashCode) +
    (payments.hashCode) +
    (remainingAmount.hashCode);

  @override
  String toString() => 'InstallmentPlan[canRecordCash=$canRecordCash, canUploadReceipt=$canUploadReceipt, installments=$installments, nextDueDate=$nextDueDate, overdueAmount=$overdueAmount, paidAmount=$paidAmount, payments=$payments, remainingAmount=$remainingAmount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'canRecordCash'] = this.canRecordCash;
      json[r'canUploadReceipt'] = this.canUploadReceipt;
      json[r'installments'] = this.installments;
    if (this.nextDueDate != null) {
      json[r'nextDueDate'] = _dateFormatter.format(this.nextDueDate!.toUtc());
    } else {
      json[r'nextDueDate'] = null;
    }
      json[r'overdueAmount'] = this.overdueAmount;
      json[r'paidAmount'] = this.paidAmount;
      json[r'payments'] = this.payments;
      json[r'remainingAmount'] = this.remainingAmount;
    return json;
  }

  /// Returns a new [InstallmentPlan] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentPlan? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentPlan[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentPlan[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentPlan(
        canRecordCash: mapValueOfType<bool>(json, r'canRecordCash')!,
        canUploadReceipt: mapValueOfType<bool>(json, r'canUploadReceipt')!,
        installments: InstallmentBalance.listFromJson(json[r'installments']),
        nextDueDate: mapDateTime(json, r'nextDueDate', r''),
        overdueAmount: mapValueOfType<int>(json, r'overdueAmount')!,
        paidAmount: mapValueOfType<int>(json, r'paidAmount')!,
        payments: InstallmentPayment.listFromJson(json[r'payments']),
        remainingAmount: mapValueOfType<int>(json, r'remainingAmount')!,
      );
    }
    return null;
  }

  static List<InstallmentPlan> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentPlan>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentPlan.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentPlan> mapFromJson(dynamic json) {
    final map = <String, InstallmentPlan>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentPlan.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentPlan-objects as value to a dart map
  static Map<String, List<InstallmentPlan>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentPlan>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentPlan.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'canRecordCash',
    'canUploadReceipt',
    'installments',
    'overdueAmount',
    'paidAmount',
    'payments',
    'remainingAmount',
  };
}

