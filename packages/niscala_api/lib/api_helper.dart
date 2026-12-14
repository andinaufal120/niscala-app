//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of niscala_api;

class QueryParam {
  const QueryParam(this.name, this.value);

  final String name;
  final String value;

  @override
  String toString() => '${Uri.encodeQueryComponent(name)}=${Uri.encodeQueryComponent(value)}';
}

// Ported from the Java version.
Iterable<QueryParam> _queryParams(String collectionFormat, String name, dynamic value,) {
  // Assertions to run in debug mode only.
  assert(name.isNotEmpty, 'Parameter cannot be an empty string.');

  final params = <QueryParam>[];

  if (value is List) {
    if (collectionFormat == 'multi') {
      return value.map((dynamic v) => QueryParam(name, parameterToString(v)),);
    }

    // Default collection format is 'csv'.
    if (collectionFormat.isEmpty) {
      collectionFormat = 'csv'; // ignore: parameter_assignments
    }

    final delimiter = _delimiters[collectionFormat] ?? ',';

    params.add(QueryParam(name, value.map<dynamic>(parameterToString).join(delimiter),));
  } else if (value != null) {
    params.add(QueryParam(name, parameterToString(value)));
  }

  return params;
}

/// Format the given parameter object into a [String].
String parameterToString(dynamic value) {
  if (value == null) {
    return '';
  }
  if (value is DateTime) {
    return value.toUtc().toIso8601String();
  }
  if (value is BillingCycle) {
    return BillingCycleTypeTransformer().encode(value).toString();
  }
  if (value is ComplaintClassificationState) {
    return ComplaintClassificationStateTypeTransformer().encode(value).toString();
  }
  if (value is ComplaintHistoryEvent) {
    return ComplaintHistoryEventTypeTransformer().encode(value).toString();
  }
  if (value is ComplaintStatus) {
    return ComplaintStatusTypeTransformer().encode(value).toString();
  }
  if (value is ComplaintStatusFilter) {
    return ComplaintStatusFilterTypeTransformer().encode(value).toString();
  }
  if (value is ComplaintUrgency) {
    return ComplaintUrgencyTypeTransformer().encode(value).toString();
  }
  if (value is EditableAccountStatus) {
    return EditableAccountStatusTypeTransformer().encode(value).toString();
  }
  if (value is InstallmentPaymentStatus) {
    return InstallmentPaymentStatusTypeTransformer().encode(value).toString();
  }
  if (value is InstallmentRequestStatus) {
    return InstallmentRequestStatusTypeTransformer().encode(value).toString();
  }
  if (value is InvitationBlocker) {
    return InvitationBlockerTypeTransformer().encode(value).toString();
  }
  if (value is InvitationLinkStatus) {
    return InvitationLinkStatusTypeTransformer().encode(value).toString();
  }
  if (value is InvitationRole) {
    return InvitationRoleTypeTransformer().encode(value).toString();
  }
  if (value is LoginMethod) {
    return LoginMethodTypeTransformer().encode(value).toString();
  }
  if (value is ManagerAccountStatus) {
    return ManagerAccountStatusTypeTransformer().encode(value).toString();
  }
  if (value is NotificationCategory) {
    return NotificationCategoryTypeTransformer().encode(value).toString();
  }
  if (value is NotificationType) {
    return NotificationTypeTypeTransformer().encode(value).toString();
  }
  if (value is NotificationUrgencyScope) {
    return NotificationUrgencyScopeTypeTransformer().encode(value).toString();
  }
  if (value is Occupancy) {
    return OccupancyTypeTransformer().encode(value).toString();
  }
  if (value is OrderStatus) {
    return OrderStatusTypeTransformer().encode(value).toString();
  }
  if (value is PaidPlanCode) {
    return PaidPlanCodeTypeTransformer().encode(value).toString();
  }
  if (value is PaymentMethod) {
    return PaymentMethodTypeTransformer().encode(value).toString();
  }
  if (value is PaymentStatus) {
    return PaymentStatusTypeTransformer().encode(value).toString();
  }
  if (value is PlanCode) {
    return PlanCodeTypeTransformer().encode(value).toString();
  }
  if (value is SubscriptionPeriod) {
    return SubscriptionPeriodTypeTransformer().encode(value).toString();
  }
  if (value is SubscriptionStatus) {
    return SubscriptionStatusTypeTransformer().encode(value).toString();
  }
  if (value is TenantAccountStatus) {
    return TenantAccountStatusTypeTransformer().encode(value).toString();
  }
  if (value is UserAccountStatus) {
    return UserAccountStatusTypeTransformer().encode(value).toString();
  }
  if (value is UserRole) {
    return UserRoleTypeTransformer().encode(value).toString();
  }
  return value.toString();
}

/// Returns the decoded body as UTF-8 if the given headers indicate an 'application/json'
/// content type. Otherwise, returns the decoded body as decoded by dart:http package.
Future<String> _decodeBodyBytes(Response response) async {
  final contentType = response.headers['content-type'];
  return contentType != null && contentType.toLowerCase().startsWith('application/json')
    ? response.bodyBytes.isEmpty ? '' : utf8.decode(response.bodyBytes)
    : response.body;
}

/// Returns a valid [T] value found at the specified Map [key], null otherwise.
T? mapValueOfType<T>(dynamic map, String key) {
  final dynamic value = map is Map ? map[key] : null;
  if (T == double && value is int) {
    return value.toDouble() as T;
  }
  return value is T ? value : null;
}

/// Returns a valid Map<K, V> found at the specified Map [key], null otherwise.
Map<K, V>? mapCastOfType<K, V>(dynamic map, String key) {
  final dynamic value = map is Map ? map[key] : null;
  return value is Map ? value.cast<K, V>() : null;
}

/// Returns a valid [DateTime] found at the specified Map [key], null otherwise.
DateTime? mapDateTime(dynamic map, String key, [String? pattern]) {
  final dynamic value = map is Map ? map[key] : null;
  if (value != null) {
    int? millis;
    if (value is int) {
      millis = value;
    } else if (value is String) {
      if (_isEpochMarker(pattern)) {
        millis = int.tryParse(value);
      } else {
        return DateTime.tryParse(value);
      }
    }
    if (millis != null) {
      return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
    }
  }
  return null;
}
