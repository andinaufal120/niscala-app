import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/features/complaints/data/complaint_repository.dart';
import 'package:niscala_api/api.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

http.Response _ok(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: _jsonHeaders);

http.Response _failure(String code) => http.Response(
  jsonEncode({'code': code, 'field': null, 'message': 'English message'}),
  409,
  headers: _jsonHeaders,
);

Map<String, Object?> _complaintJson({
  String status = 'new',
  String? editedAt,
  String? withdrawnAt,
  String? tenantUrgency,
  List<Map<String, Object?>> statusChanges = const [],
}) => {
  'id': 'c1',
  'description': 'Keran air di kamar mandi bocor sejak kemarin.',
  'status': status,
  'property': {'id': 'p1', 'name': 'Kos Melati'},
  'room': {'id': 'r1', 'number': '08'},
  'tenantName': 'Budi Santoso',
  'createdAt': '2026-10-18T12:00:00Z',
  'editedAt': editedAt,
  'withdrawnAt': withdrawnAt,
  'tenantUrgency': tenantUrgency,
  'hasPhoto': true,
  'classification': null,
  'classificationState': null,
  'classificationWithheld': false,
  'statusChanges': statusChanges,
};

Map<String, Object?> _summaryJson({
  String? tenantUrgency,
  Map<String, Object?>? classification,
}) => {
  'id': 'c1',
  'description': 'Keran air di kamar mandi bocor sejak kemarin.',
  'status': 'new',
  'property': {'id': 'p1', 'name': 'Kos Melati'},
  'room': {'id': 'r1', 'number': '08'},
  'tenantName': 'Budi Santoso',
  'createdAt': '2026-10-18T12:00:00Z',
  'editedAt': null,
  'withdrawnAt': null,
  'tenantUrgency': tenantUrgency,
  'hasPhoto': false,
  'classification': classification,
  'classificationState': null,
  'classificationWithheld': false,
};

class _Harness {
  _Harness(http.Response Function(http.Request request) respond) {
    final client = MockClient((request) async {
      requests.add(request);
      return respond(request);
    });
    repository = ApiComplaintRepository(
      complaints: ComplaintsApi(
        ApiClient(basePath: 'http://api.test')..client = client,
      ),
    );
  }

  final requests = <http.Request>[];
  late final ApiComplaintRepository repository;

  http.Request get request => requests.single;
  Map<String, dynamic> get body =>
      jsonDecode(request.body) as Map<String, dynamic>;
}

Matcher _failureMatcher(String code) => isA<ApiFailure>()
    .having((failure) => failure.code, 'code', code)
    .having((failure) => failure.statusCode, 'status', 409);

void main() {
  group('list filters', () {
    test('sends property, visible urgency and status to the API', () async {
      final h = _Harness((_) => _ok({'items': []}));

      await h.repository.list(
        propertyId: 'p1',
        urgency: ComplaintUrgency.high,
        status: ComplaintStatusFilter.withdrawn,
      );

      expect(h.request.method, 'GET');
      expect(h.request.url.path, '/complaints');
      expect(h.request.url.queryParameters, {
        'propertyId': 'p1',
        'urgency': 'high',
        'status': 'withdrawn',
      });
    });

    test('omits unset filters', () async {
      final h = _Harness((_) => _ok({'items': []}));

      await h.repository.list();

      expect(h.request.url.queryParameters, isEmpty);
    });
  });

  group('tenant urgency', () {
    test('includes optional urgency when submitting a complaint', () async {
      final h = _Harness((_) => _ok(_complaintJson(), 201));

      await h.repository.submit(
        'Keran air di kamar mandi bocor sejak kemarin.',
        'r1',
        tenantUrgency: ComplaintUrgency.high,
      );

      expect(h.request.method, 'POST');
      expect(h.request.url.path, '/complaints');
      expect(h.body, {
        'description': 'Keran air di kamar mandi bocor sejak kemarin.',
        'roomId': 'r1',
        'tenantUrgency': 'high',
      });
    });

    test(
      'maps tenant urgency separately from classification urgency',
      () async {
        final h = _Harness(
          (_) => _ok({
            'items': [
              {
                ..._summaryJson(
                  tenantUrgency: 'high',
                  classification: {
                    'category': 'Listrik',
                    'urgency': 'low',
                    'suggestedAction': null,
                    'classifiedByName': 'Siti Pemilik',
                    'originalAiClassification': null,
                  },
                ),
              },
            ],
          }),
        );

        final item = (await h.repository.list()).single;

        expect(item.tenantUrgency, ComplaintUrgency.high);
        expect(item.classification!.urgency, ComplaintUrgency.low);
      },
    );
  });

  group('editing', () {
    test('patches only the requested description and urgency fields', () async {
      final h = _Harness(
        (_) => _ok(
          _complaintJson(
            editedAt: '2026-10-20T08:30:00Z',
            tenantUrgency: 'medium',
          ),
        ),
      );

      final result = await h.repository.edit(
        'c1',
        ComplaintEditInput(
          description: 'Keran mandi menetes deras sejak pagi hari.',
          tenantUrgency: ComplaintUrgency.medium,
        ),
      );

      expect(h.request.method, 'PATCH');
      expect(h.request.url.path, '/complaints/c1');
      expect(h.body, {
        'description': 'Keran mandi menetes deras sejak pagi hari.',
        'tenantUrgency': 'medium',
      });
      expect(result.editedAt, DateTime.utc(2026, 10, 20, 8, 30));
      expect(result.tenantUrgency, ComplaintUrgency.medium);
      expect(result.createdAt, DateTime.utc(2026, 10, 18, 12));
      expect(result.room.number, '08');
      expect(result.hasPhoto, isTrue);
    });

    test('maps a stale-status response without hiding the API code', () async {
      final h = _Harness((_) => _failure('COMPLAINT_NOT_NEW'));

      await expectLater(
        h.repository.edit(
          'c1',
          ComplaintEditInput(
            description: 'Pipa kamar mandi bocor cukup deras.',
          ),
        ),
        throwsA(_failureMatcher('COMPLAINT_NOT_NEW')),
      );
    });
  });

  group('withdrawal', () {
    test(
      'posts the withdrawal action and maps terminal state and history',
      () async {
        final h = _Harness(
          (_) => _ok(
            _complaintJson(
              status: 'done',
              withdrawnAt: '2026-10-20T08:30:00Z',
              statusChanges: [
                {
                  'status': 'new',
                  'handlingNote': null,
                  'changedAt': '2026-10-18T12:00:00Z',
                  'actorId': 'tenant-1',
                  'event': null,
                },
                {
                  'status': 'done',
                  'handlingNote': null,
                  'changedAt': '2026-10-20T08:30:00Z',
                  'actorId': 'tenant-1',
                  'event': 'withdrawn',
                },
              ],
            ),
          ),
        );

        final result = await h.repository.withdraw('c1');

        expect(h.request.method, 'POST');
        expect(h.request.url.path, '/complaints/c1/withdrawals');
        expect(result.status, ComplaintStatus.done);
        expect(result.withdrawnAt, DateTime.utc(2026, 10, 20, 8, 30));
        expect(
          result.statusChanges.last.event,
          ComplaintHistoryEvent.withdrawn,
        );
        expect(result.statusChanges.last.actorId, 'tenant-1');
        expect(result.statusChanges.first.status, ComplaintStatus.new_);
        expect(result.hasPhoto, isTrue);
      },
    );

    test('maps a stale-status response for withdrawal', () async {
      final h = _Harness((_) => _failure('COMPLAINT_NOT_NEW'));

      await expectLater(
        h.repository.withdraw('c1'),
        throwsA(_failureMatcher('COMPLAINT_NOT_NEW')),
      );
    });
  });

  group('management transitions', () {
    for (final (status, note) in [
      (ComplaintStatus.done, 'Keran sudah diperbaiki.'),
      (ComplaintStatus.inProgress, 'Pemeriksaan dilanjutkan besok.'),
    ]) {
      test(
        'sends the explicit target and required reason for $status',
        () async {
          final h = _Harness(
            (_) => _ok(_complaintJson(status: status.value), 201),
          );

          await h.repository.changeStatus(
            'c1',
            status,
            handlingNote: '  $note  ',
          );

          expect(h.request.method, 'POST');
          expect(h.request.url.path, '/complaints/c1/status-changes');
          expect(h.body, {'status': status.value, 'handlingNote': note});
        },
      );
    }
  });
}
