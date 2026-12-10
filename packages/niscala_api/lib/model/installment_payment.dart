//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class InstallmentPayment {
  /// Returns a new [InstallmentPayment] instance.
  InstallmentPayment({
    required this.amount,
    required this.id,
    required this.method,
    this.reason,
    required this.receivedOn,
    required this.status,
  });

  int amount;

  String id;

  PaymentMethod method;

  String? reason;

  DateTime receivedOn;

  InstallmentPaymentStatus status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InstallmentPayment &&
    other.amount == amount &&
    other.id == id &&
    other.method == method &&
    other.reason == reason &&
    other.receivedOn == receivedOn &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amount.hashCode) +
    (id.hashCode) +
    (method.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (receivedOn.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'InstallmentPayment[amount=$amount, id=$id, method=$method, reason=$reason, receivedOn=$receivedOn, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount'] = this.amount;
      json[r'id'] = this.id;
      json[r'method'] = this.method;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
      json[r'receivedOn'] = _dateFormatter.format(this.receivedOn.toUtc());
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [InstallmentPayment] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InstallmentPayment? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InstallmentPayment[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InstallmentPayment[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InstallmentPayment(
        amount: mapValueOfType<int>(json, r'amount')!,
        id: mapValueOfType<String>(json, r'id')!,
        method: PaymentMethod.fromJson(json[r'method'])!,
        reason: mapValueOfType<String>(json, r'reason'),
        receivedOn: mapDateTime(json, r'receivedOn', r'')!,
        status: InstallmentPaymentStatus.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<InstallmentPayment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentPayment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentPayment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InstallmentPayment> mapFromJson(dynamic json) {
    final map = <String, InstallmentPayment>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InstallmentPayment.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InstallmentPayment-objects as value to a dart map
  static Map<String, List<InstallmentPayment>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InstallmentPayment>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InstallmentPayment.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount',
    'id',
    'method',
    'receivedOn',
    'status',
  };
}

