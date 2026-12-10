//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

/// The review or correction state of a payment entry.
class InstallmentPaymentStatus {
  /// Instantiate a new enum with the provided [value].
  const InstallmentPaymentStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const awaitingVerification = InstallmentPaymentStatus._(r'awaitingVerification');
  static const recorded = InstallmentPaymentStatus._(r'recorded');
  static const rejected = InstallmentPaymentStatus._(r'rejected');
  static const voided = InstallmentPaymentStatus._(r'voided');

  /// List of all possible values in this [enum][InstallmentPaymentStatus].
  static const values = <InstallmentPaymentStatus>[
    awaitingVerification,
    recorded,
    rejected,
    voided,
  ];

  static InstallmentPaymentStatus? fromJson(dynamic value) => InstallmentPaymentStatusTypeTransformer().decode(value);

  static List<InstallmentPaymentStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentPaymentStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentPaymentStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstallmentPaymentStatus] to String,
/// and [decode] dynamic data back to [InstallmentPaymentStatus].
class InstallmentPaymentStatusTypeTransformer {
  factory InstallmentPaymentStatusTypeTransformer() => _instance ??= const InstallmentPaymentStatusTypeTransformer._();

  const InstallmentPaymentStatusTypeTransformer._();

  String encode(InstallmentPaymentStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a InstallmentPaymentStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstallmentPaymentStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'awaitingVerification': return InstallmentPaymentStatus.awaitingVerification;
        case r'recorded': return InstallmentPaymentStatus.recorded;
        case r'rejected': return InstallmentPaymentStatus.rejected;
        case r'voided': return InstallmentPaymentStatus.voided;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstallmentPaymentStatusTypeTransformer] instance.
  static InstallmentPaymentStatusTypeTransformer? _instance;
}

