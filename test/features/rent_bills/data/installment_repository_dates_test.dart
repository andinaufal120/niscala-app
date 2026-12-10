import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala_api/api.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

ApiInstallmentRepository _repository(
  http.Response Function(http.Request) respond,
) {
  final client = ApiClient(basePath: 'http://api.test')
    ..client = MockClient((request) async => respond(request));
  return ApiInstallmentRepository(client);
}

Map<String, dynamic> _body(http.Request request) =>
    jsonDecode(request.body) as Map<String, dynamic>;

http.Response _proposalResponse(
  List<Map<String, Object>> installments, {
  required int version,
  required int status,
}) => http.Response(
  jsonEncode({
    'id': 'request-1',
    'rentBillId': 'bill-1',
    'status': 'pending',
    'version': version,
    'installments': installments,
    'revisions': [
      {'version': version, 'installments': installments},
    ],
    'canDecide': false,
  }),
  status,
  headers: _jsonHeaders,
);

void main() {
  test(
    'propose sends each selected calendar date without changing inputs',
    () async {
      final first = DateTime(2027, 1, 1);
      final second = DateTime(2027, 1, 15);
      const expected = [
        {'amount': 600000, 'dueDate': '2027-01-01'},
        {'amount': 900000, 'dueDate': '2027-01-15'},
      ];
      final installments = [
        Installment(amount: 600000, dueDate: first),
        Installment(amount: 900000, dueDate: second),
      ];
      late http.Request sent;
      final repository = _repository((request) {
        sent = request;
        return _proposalResponse(expected, version: 1, status: 201);
      });

      await repository.propose('bill-1', installments);

      expect(sent.method, 'POST');
      expect(sent.url.path, '/rent-bills/bill-1/installment-requests');
      expect(_body(sent), {'installments': expected});
      expect(installments.map((installment) => installment.dueDate), [
        first,
        second,
      ]);
    },
  );

  test(
    'replace preserves the selected dates and the proposal version',
    () async {
      const expected = [
        {'amount': 750000, 'dueDate': '2026-12-01'},
        {'amount': 750000, 'dueDate': '2026-12-31'},
      ];
      late http.Request sent;
      final repository = _repository((request) {
        sent = request;
        return _proposalResponse(expected, version: 2, status: 200);
      });

      await repository.replace('bill-1', 'request-1', 1, [
        Installment(amount: 750000, dueDate: DateTime(2026, 12, 1)),
        Installment(amount: 750000, dueDate: DateTime.utc(2026, 12, 31)),
      ]);

      expect(sent.method, 'PUT');
      expect(
        sent.url.path,
        '/rent-bills/bill-1/installment-requests/request-1',
      );
      expect(_body(sent), {'version': 1, 'installments': expected});
    },
  );

  test('cash sends the selected receipt date at the month boundary', () async {
    late http.Request sent;
    final repository = _repository((request) {
      sent = request;
      return http.Response(
        jsonEncode({
          'id': 'payment-1',
          'amount': 400000,
          'method': 'cash',
          'status': 'recorded',
          'receivedOn': '2026-12-01',
          'reason': null,
        }),
        201,
        headers: _jsonHeaders,
      );
    });

    await repository.cash('bill-1', 400000, DateTime(2026, 12, 1));

    expect(sent.method, 'POST');
    expect(sent.url.path, '/rent-bills/bill-1/installment-payments/cash');
    expect(_body(sent), {'amount': 400000, 'receivedOn': '2026-12-01'});
  });
}
