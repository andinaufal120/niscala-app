//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

/// Where a proposal is in its review.
class InstallmentRequestStatus {
  /// Instantiate a new enum with the provided [value].
  const InstallmentRequestStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = InstallmentRequestStatus._(r'pending');
  static const approved = InstallmentRequestStatus._(r'approved');
  static const declined = InstallmentRequestStatus._(r'declined');
  static const withdrawn = InstallmentRequestStatus._(r'withdrawn');
  static const closed = InstallmentRequestStatus._(r'closed');

  /// List of all possible values in this [enum][InstallmentRequestStatus].
  static const values = <InstallmentRequestStatus>[
    pending,
    approved,
    declined,
    withdrawn,
    closed,
  ];

  static InstallmentRequestStatus? fromJson(dynamic value) => InstallmentRequestStatusTypeTransformer().decode(value);

  static List<InstallmentRequestStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InstallmentRequestStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InstallmentRequestStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InstallmentRequestStatus] to String,
/// and [decode] dynamic data back to [InstallmentRequestStatus].
class InstallmentRequestStatusTypeTransformer {
  factory InstallmentRequestStatusTypeTransformer() => _instance ??= const InstallmentRequestStatusTypeTransformer._();

  const InstallmentRequestStatusTypeTransformer._();

  String encode(InstallmentRequestStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a InstallmentRequestStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InstallmentRequestStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return InstallmentRequestStatus.pending;
        case r'approved': return InstallmentRequestStatus.approved;
        case r'declined': return InstallmentRequestStatus.declined;
        case r'withdrawn': return InstallmentRequestStatus.withdrawn;
        case r'closed': return InstallmentRequestStatus.closed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InstallmentRequestStatusTypeTransformer] instance.
  static InstallmentRequestStatusTypeTransformer? _instance;
}

