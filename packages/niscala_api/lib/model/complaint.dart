//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class Complaint {
  /// Returns a new [Complaint] instance.
  Complaint({
    this.classification,
    this.classificationState,
    required this.classificationWithheld,
    required this.createdAt,
    required this.description,
    this.editedAt,
    required this.hasPhoto,
    required this.id,
    required this.property,
    required this.room,
    required this.status,
    this.statusChanges = const [],
    required this.tenantName,
    this.tenantUrgency,
    this.withdrawnAt,
  });

  ComplaintClassification? classification;

  ComplaintClassificationState? classificationState;

  /// True when an AI result exists but is withheld.
  bool classificationWithheld;

  DateTime createdAt;

  String description;

  DateTime? editedAt;

  bool hasPhoto;

  String id;

  PropertyRef property;

  RoomRef room;

  ComplaintStatus status;

  List<ComplaintStatusChange> statusChanges;

  String tenantName;

  ComplaintUrgency? tenantUrgency;

  DateTime? withdrawnAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Complaint &&
    other.classification == classification &&
    other.classificationState == classificationState &&
    other.classificationWithheld == classificationWithheld &&
    other.createdAt == createdAt &&
    other.description == description &&
    other.editedAt == editedAt &&
    other.hasPhoto == hasPhoto &&
    other.id == id &&
    other.property == property &&
    other.room == room &&
    other.status == status &&
    _deepEquality.equals(other.statusChanges, statusChanges) &&
    other.tenantName == tenantName &&
    other.tenantUrgency == tenantUrgency &&
    other.withdrawnAt == withdrawnAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (classification == null ? 0 : classification!.hashCode) +
    (classificationState == null ? 0 : classificationState!.hashCode) +
    (classificationWithheld.hashCode) +
    (createdAt.hashCode) +
    (description.hashCode) +
    (editedAt == null ? 0 : editedAt!.hashCode) +
    (hasPhoto.hashCode) +
    (id.hashCode) +
    (property.hashCode) +
    (room.hashCode) +
    (status.hashCode) +
    (statusChanges.hashCode) +
    (tenantName.hashCode) +
    (tenantUrgency == null ? 0 : tenantUrgency!.hashCode) +
    (withdrawnAt == null ? 0 : withdrawnAt!.hashCode);

  @override
  String toString() => 'Complaint[classification=$classification, classificationState=$classificationState, classificationWithheld=$classificationWithheld, createdAt=$createdAt, description=$description, editedAt=$editedAt, hasPhoto=$hasPhoto, id=$id, property=$property, room=$room, status=$status, statusChanges=$statusChanges, tenantName=$tenantName, tenantUrgency=$tenantUrgency, withdrawnAt=$withdrawnAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.classification != null) {
      json[r'classification'] = this.classification;
    } else {
      json[r'classification'] = null;
    }
    if (this.classificationState != null) {
      json[r'classificationState'] = this.classificationState;
    } else {
      json[r'classificationState'] = null;
    }
      json[r'classificationWithheld'] = this.classificationWithheld;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'description'] = this.description;
    if (this.editedAt != null) {
      json[r'editedAt'] = this.editedAt!.toUtc().toIso8601String();
    } else {
      json[r'editedAt'] = null;
    }
      json[r'hasPhoto'] = this.hasPhoto;
      json[r'id'] = this.id;
      json[r'property'] = this.property;
      json[r'room'] = this.room;
      json[r'status'] = this.status;
      json[r'statusChanges'] = this.statusChanges;
      json[r'tenantName'] = this.tenantName;
    if (this.tenantUrgency != null) {
      json[r'tenantUrgency'] = this.tenantUrgency;
    } else {
      json[r'tenantUrgency'] = null;
    }
    if (this.withdrawnAt != null) {
      json[r'withdrawnAt'] = this.withdrawnAt!.toUtc().toIso8601String();
    } else {
      json[r'withdrawnAt'] = null;
    }
    return json;
  }

  /// Returns a new [Complaint] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Complaint? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Complaint[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Complaint[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Complaint(
        classification: ComplaintClassification.fromJson(json[r'classification']),
        classificationState: ComplaintClassificationState.fromJson(json[r'classificationState']),
        classificationWithheld: mapValueOfType<bool>(json, r'classificationWithheld')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        description: mapValueOfType<String>(json, r'description')!,
        editedAt: mapDateTime(json, r'editedAt', r''),
        hasPhoto: mapValueOfType<bool>(json, r'hasPhoto')!,
        id: mapValueOfType<String>(json, r'id')!,
        property: PropertyRef.fromJson(json[r'property'])!,
        room: RoomRef.fromJson(json[r'room'])!,
        status: ComplaintStatus.fromJson(json[r'status'])!,
        statusChanges: ComplaintStatusChange.listFromJson(json[r'statusChanges']),
        tenantName: mapValueOfType<String>(json, r'tenantName')!,
        tenantUrgency: ComplaintUrgency.fromJson(json[r'tenantUrgency']),
        withdrawnAt: mapDateTime(json, r'withdrawnAt', r''),
      );
    }
    return null;
  }

  static List<Complaint> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Complaint>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Complaint.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Complaint> mapFromJson(dynamic json) {
    final map = <String, Complaint>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Complaint.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Complaint-objects as value to a dart map
  static Map<String, List<Complaint>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Complaint>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Complaint.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'classificationWithheld',
    'createdAt',
    'description',
    'hasPhoto',
    'id',
    'property',
    'room',
    'status',
    'statusChanges',
    'tenantName',
  };
}

