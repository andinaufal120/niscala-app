//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

/// A complaint status to match, including terminal withdrawals.
class ComplaintStatusFilter {
  /// Instantiate a new enum with the provided [value].
  const ComplaintStatusFilter._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const new_ = ComplaintStatusFilter._(r'new');
  static const inProgress = ComplaintStatusFilter._(r'inProgress');
  static const done = ComplaintStatusFilter._(r'done');
  static const withdrawn = ComplaintStatusFilter._(r'withdrawn');

  /// List of all possible values in this [enum][ComplaintStatusFilter].
  static const values = <ComplaintStatusFilter>[
    new_,
    inProgress,
    done,
    withdrawn,
  ];

  static ComplaintStatusFilter? fromJson(dynamic value) => ComplaintStatusFilterTypeTransformer().decode(value);

  static List<ComplaintStatusFilter> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ComplaintStatusFilter>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ComplaintStatusFilter.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ComplaintStatusFilter] to String,
/// and [decode] dynamic data back to [ComplaintStatusFilter].
class ComplaintStatusFilterTypeTransformer {
  factory ComplaintStatusFilterTypeTransformer() => _instance ??= const ComplaintStatusFilterTypeTransformer._();

  const ComplaintStatusFilterTypeTransformer._();

  String encode(ComplaintStatusFilter data) => data.value;

  /// Decodes a [dynamic value][data] to a ComplaintStatusFilter.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ComplaintStatusFilter? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'new': return ComplaintStatusFilter.new_;
        case r'inProgress': return ComplaintStatusFilter.inProgress;
        case r'done': return ComplaintStatusFilter.done;
        case r'withdrawn': return ComplaintStatusFilter.withdrawn;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ComplaintStatusFilterTypeTransformer] instance.
  static ComplaintStatusFilterTypeTransformer? _instance;
}

