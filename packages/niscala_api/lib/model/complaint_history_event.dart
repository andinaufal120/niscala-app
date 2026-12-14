//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

/// An outcome recorded in addition to the compatible wire status.
class ComplaintHistoryEvent {
  /// Instantiate a new enum with the provided [value].
  const ComplaintHistoryEvent._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const withdrawn = ComplaintHistoryEvent._(r'withdrawn');

  /// List of all possible values in this [enum][ComplaintHistoryEvent].
  static const values = <ComplaintHistoryEvent>[
    withdrawn,
  ];

  static ComplaintHistoryEvent? fromJson(dynamic value) => ComplaintHistoryEventTypeTransformer().decode(value);

  static List<ComplaintHistoryEvent> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ComplaintHistoryEvent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ComplaintHistoryEvent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ComplaintHistoryEvent] to String,
/// and [decode] dynamic data back to [ComplaintHistoryEvent].
class ComplaintHistoryEventTypeTransformer {
  factory ComplaintHistoryEventTypeTransformer() => _instance ??= const ComplaintHistoryEventTypeTransformer._();

  const ComplaintHistoryEventTypeTransformer._();

  String encode(ComplaintHistoryEvent data) => data.value;

  /// Decodes a [dynamic value][data] to a ComplaintHistoryEvent.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ComplaintHistoryEvent? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'withdrawn': return ComplaintHistoryEvent.withdrawn;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ComplaintHistoryEventTypeTransformer] instance.
  static ComplaintHistoryEventTypeTransformer? _instance;
}

