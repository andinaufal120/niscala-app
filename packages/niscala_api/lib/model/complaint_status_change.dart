//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class ComplaintStatusChange {
  /// Returns a new [ComplaintStatusChange] instance.
  ComplaintStatusChange({
    this.actorId,
    required this.changedAt,
    this.event,
    this.handlingNote,
    required this.status,
  });

  String? actorId;

  DateTime changedAt;

  ComplaintHistoryEvent? event;

  String? handlingNote;

  ComplaintStatus status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ComplaintStatusChange &&
    other.actorId == actorId &&
    other.changedAt == changedAt &&
    other.event == event &&
    other.handlingNote == handlingNote &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (actorId == null ? 0 : actorId!.hashCode) +
    (changedAt.hashCode) +
    (event == null ? 0 : event!.hashCode) +
    (handlingNote == null ? 0 : handlingNote!.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'ComplaintStatusChange[actorId=$actorId, changedAt=$changedAt, event=$event, handlingNote=$handlingNote, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.actorId != null) {
      json[r'actorId'] = this.actorId;
    } else {
      json[r'actorId'] = null;
    }
      json[r'changedAt'] = this.changedAt.toUtc().toIso8601String();
    if (this.event != null) {
      json[r'event'] = this.event;
    } else {
      json[r'event'] = null;
    }
    if (this.handlingNote != null) {
      json[r'handlingNote'] = this.handlingNote;
    } else {
      json[r'handlingNote'] = null;
    }
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [ComplaintStatusChange] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ComplaintStatusChange? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ComplaintStatusChange[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ComplaintStatusChange[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ComplaintStatusChange(
        actorId: mapValueOfType<String>(json, r'actorId'),
        changedAt: mapDateTime(json, r'changedAt', r'')!,
        event: ComplaintHistoryEvent.fromJson(json[r'event']),
        handlingNote: mapValueOfType<String>(json, r'handlingNote'),
        status: ComplaintStatus.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<ComplaintStatusChange> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ComplaintStatusChange>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ComplaintStatusChange.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ComplaintStatusChange> mapFromJson(dynamic json) {
    final map = <String, ComplaintStatusChange>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ComplaintStatusChange.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ComplaintStatusChange-objects as value to a dart map
  static Map<String, List<ComplaintStatusChange>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ComplaintStatusChange>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ComplaintStatusChange.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'changedAt',
    'status',
  };
}

