import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:niscala/features/properties/data/property_repository.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/fields.dart';
import 'property_ui_helpers.dart';

const _name = 'Nama properti (wajib)';
const _address = 'Alamat (wajib)';
const _save = 'Simpan Properti';
const _edit = 'Simpan Perubahan';
const _query = 'Jl. Melati';
const _matchAddress = 'Jl. Melati 5, Bandung, Indonesia';
const _matchId = 'geoapify-match';
const _manualAddress = 'Gang Melati RT 05, rumah tanpa nomor';
const _addPath = '/properti/tambah';
const _detailPath = '/properti/p1';
const _editPath = '$_detailPath/ubah';

Finder get _unverified => find.textContaining(
  RegExp('belum terverifikasi', caseSensitive: false),
  findRichText: true,
);
Finder get _verified => find.textContaining(
  RegExp(r'^(?:alamat )?terverifikasi\b', caseSensitive: false),
  findRichText: true,
);

http.Response _json(Object value, [int status = 200]) => http.Response(
  jsonEncode(value),
  status,
  headers: const {'content-type': 'application/json; charset=utf-8'},
);

http.Response _lookupResult({bool hasMatch = true}) => _json({
  'items': [
    if (hasMatch) {'placeId': _matchId, 'address': _matchAddress},
  ],
});

http.Response _error(String code, int status, {String? field}) => _json({
  'code': code,
  'message': 'English text from the API',
  'field': field,
}, status);

class _Backend {
  _Backend({bool existing = false, bool verified = false}) {
    if (existing) {
      property = _property(
        address: verified ? _matchAddress : _manualAddress,
        placeId: verified ? _matchId : null,
      );
    }
    client = ApiClient(basePath: 'http://api.test')..client = MockClient(_send);
  }

  late final ApiClient client;
  final queries = <String>[];
  final writes = <Map<String, dynamic>>[];
  Map<String, Object?>? property;
  FutureOr<http.Response> Function(String query) search = (_) =>
      _lookupResult();
  bool rejectSelectedSave = false;
  Completer<void>? writeGate;

  Map<String, Object?> _property({
    String name = 'Kos Melati',
    required String address,
    String? placeId,
  }) => {
    'version': 1,
    'id': 'p1',
    'name': name,
    'address': address,
    'addressVerified': placeId != null,
    'addressPlaceId': placeId,
    'bankAccount': null,
    'roomCount': 0,
    'occupiedRoomCount': 0,
    'vacantRoomCount': 0,
    'managers': [],
    'editable': true,
  };

  Future<http.Response> _send(http.Request request) async {
    switch ((request.method, request.url.path)) {
      case ('GET', '/property-addresses/search'):
        final query = request.url.queryParameters['q']!;
        queries.add(query);
        return search(query);
      case ('GET', '/properties'):
        return _json({
          'items': [
            if (property case final property?)
              Map.of(property)
                ..remove('addressPlaceId')
                ..remove('bankAccount')
                ..remove('vacantRoomCount'),
          ],
        });
      case ('GET', '/properties/p1'):
        return _json(property!);
      case ('POST', '/properties') || ('PUT', '/properties/p1'):
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        writes.add(body);
        await writeGate?.future;
        final placeId = body['addressPlaceId'] as String?;
        if (rejectSelectedSave && placeId != null) {
          return _error(
            'PROPERTY_ADDRESS_MATCH_INVALID',
            422,
            field: 'addressPlaceId',
          );
        }
        property = _property(
          name: body['name'] as String,
          address: body['address'] as String,
          placeId: placeId,
        );
        return _json(property!, request.method == 'POST' ? 201 : 200);
      default:
        return _error('NOT_FOUND', 404);
    }
  }
}

Future<void> _open(
  WidgetTester tester,
  _Backend backend,
  String path, {
  bool largeText = false,
  FakeExternalLinkOpener? externalLinks,
}) async {
  final app = buildTestApp(
    store: InMemorySessionStore(storedSession(role: UserRole.owner)),
    properties: ApiPropertyRepository(
      properties: PropertiesApi(backend.client),
    ),
    apiClient: backend.client,
    externalLinks: externalLinks,
  );
  if (largeText) {
    await pumpAtLargeText(tester, app);
  } else {
    useTallScreen(tester);
    await tester.pumpWidget(app);
  }
  await tester.pumpAndSettle();
  goTo(tester, path);
  await tester.pumpAndSettle();
}

String _fieldText(WidgetTester tester, String label) =>
    labeledTextField(tester, label).controller!.text;

Future<void> _typeAddress(WidgetTester tester, String address) async {
  await tester.ensureVisible(fieldLabeled(_address));
  await typeInto(tester, _address, address);
}

Future<void> _search(WidgetTester tester, _Backend backend) async {
  await _typeAddress(tester, _query);
  await tester.pump(const Duration(seconds: 1));
  if (!backend.queries.contains(_query)) {
    final textAction = find.textContaining(
      RegExp(r'^cari alamat\b', caseSensitive: false),
    );
    final action = textAction.evaluate().isNotEmpty
        ? textAction.first
        : find.byTooltip('Cari alamat');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pump();
  }
  expect(backend.queries, contains(_query));
}

Future<void> _pickMatch(WidgetTester tester, _Backend backend) async {
  await _search(tester, backend);
  await tester.pumpAndSettle();
  await tapVisible(tester, find.text(_matchAddress));
}

void main() {
  testWidgets('manually entered property stays usable and unverified', (
    tester,
  ) async {
    final backend = _Backend()..search = (_) => _lookupResult(hasMatch: false);
    await _open(tester, backend, _addPath);
    await typeInto(tester, _name, 'Kos Manual');
    await _typeAddress(tester, _manualAddress);
    await tapVisible(tester, find.text(_save));

    expect(backend.writes.single['address'], _manualAddress);
    expect(backend.writes.single['addressPlaceId'], isNull);
    expect(backend.writes.single, isNot(contains('addressVerified')));
    expect(find.text('Kos Manual'), findsOneWidget);
    expect(_unverified, findsWidgets);

    goTo(tester, _detailPath);
    await tester.pumpAndSettle();
    expect(find.text(_manualAddress), findsOneWidget);
    expect(_unverified, findsWidgets);
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('shows attributed matches and saves the chosen provider ID', (
    tester,
  ) async {
    final backend = _Backend();
    await _open(tester, backend, _addPath, largeText: true);
    await typeInto(tester, _name, 'Kos Terpilih');
    await _search(tester, backend);
    await tester.pumpAndSettle();

    expect(find.textContaining('Geoapify', findRichText: true), findsWidgets);
    expect(
      find.textContaining('OpenStreetMap', findRichText: true),
      findsWidgets,
    );
    await expectMeetsA11yGuidelines(tester);
    await tapVisible(tester, find.text(_matchAddress));
    expect(_fieldText(tester, _address), _matchAddress);
    expect(
      find.text('Alamat dipilih, akan diverifikasi saat disimpan'),
      findsOneWidget,
    );
    expect(_verified, findsNothing);
    await tapVisible(tester, find.text(_save));

    expect(backend.writes.single['address'], _matchAddress);
    expect(backend.writes.single['addressPlaceId'], _matchId);
    expect(backend.writes.single, isNot(contains('addressVerified')));
    expect(_verified, findsWidgets);
  });

  testWidgets('provider attribution links open their canonical pages', (
    tester,
  ) async {
    final backend = _Backend();
    final links = FakeExternalLinkOpener();
    await _open(tester, backend, _addPath, externalLinks: links);
    await typeInto(tester, _name, 'Kos Terpilih');
    await _search(tester, backend);
    await tester.pumpAndSettle();

    final geoapify = find.text('Geoapify');
    final openStreetMap = find.text('© OpenStreetMap contributors');
    expect(geoapify, findsOneWidget);
    expect(openStreetMap, findsOneWidget);
    await tapVisible(tester, geoapify);
    await tapVisible(tester, openStreetMap);

    expect(links.opened, [
      Uri.parse('https://www.geoapify.com/'),
      Uri.parse('https://www.openstreetmap.org/copyright'),
    ]);
  });

  testWidgets('address and choices stay fixed while a save is pending', (
    tester,
  ) async {
    final backend = _Backend()..writeGate = Completer<void>();
    await _open(tester, backend, _addPath);
    await typeInto(tester, _name, 'Kos Terpilih');
    await _search(tester, backend);
    await tester.pumpAndSettle();

    final addressChoice = find.text(_matchAddress);
    await tester.ensureVisible(fieldLabeled(_address));
    await tester.tap(find.text(_save));
    await tester.pump();

    expect(backend.writes, hasLength(1));
    expect(backend.writes.single['address'], _query);
    expect(backend.writes.single['addressPlaceId'], isNull);
    expect(labeledTextField(tester, _address).enabled, isFalse);
    await tester.ensureVisible(addressChoice);
    await tester.tap(addressChoice);
    await tester.pump();
    expect(_fieldText(tester, _address), _query);
    expect(labeledTextField(tester, _address).enabled, isFalse);
    expect(
      find.text('Alamat dipilih, akan diverifikasi saat disimpan'),
      findsNothing,
    );

    backend.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(backend.writes.single['address'], _query);
    expect(backend.writes.single['addressPlaceId'], isNull);
  });

  testWidgets('late results do not replace a more recent manual draft', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    final backend = _Backend()
      ..search = (query) =>
          query == _query ? pending.future : _lookupResult(hasMatch: false);
    await _open(tester, backend, _addPath);
    await typeInto(tester, _name, 'Kos Manual');
    await _search(tester, backend);
    await _typeAddress(tester, _manualAddress);
    pending.complete(_lookupResult());
    await tester.pumpAndSettle();

    expect(_fieldText(tester, _address), _manualAddress);
    expect(find.text(_matchAddress), findsNothing);
    await tapVisible(tester, find.text(_save));
    expect(backend.writes.single['addressPlaceId'], isNull);
  });

  testWidgets('failed search keeps the draft and manual saving available', (
    tester,
  ) async {
    final backend = _Backend()
      ..search = (_) => _error('PROPERTY_ADDRESS_SEARCH_UNAVAILABLE', 503);
    await _open(tester, backend, _addPath, largeText: true);
    await typeInto(tester, _name, 'Kos Manual');
    await _search(tester, backend);
    await tester.pumpAndSettle();

    expect(_fieldText(tester, _name), 'Kos Manual');
    expect(_fieldText(tester, _address), _query);
    expect(find.text('English text from the API'), findsNothing);
    expect(find.text(_matchAddress), findsNothing);
    expect(
      find.textContaining(
        RegExp(
          r'pencarian.{0,80}(?:gagal|tidak|belum|alamat)|'
          r'(?:gagal|tidak dapat|belum dapat).{0,30}mencari alamat',
          caseSensitive: false,
        ),
        findRichText: true,
      ),
      findsWidgets,
    );
    await expectMeetsA11yGuidelines(tester);
    await tapVisible(tester, find.text(_save));
    expect(backend.writes.single['address'], _query);
    expect(backend.writes.single['addressPlaceId'], isNull);
  });

  testWidgets('a stale selected match keeps the draft for manual retry', (
    tester,
  ) async {
    final backend = _Backend()..rejectSelectedSave = true;
    await _open(tester, backend, _addPath);
    await typeInto(tester, _name, 'Kos Terpilih');
    await _pickMatch(tester, backend);
    await tapVisible(tester, find.text(_save));

    expect(backend.writes.single['addressPlaceId'], _matchId);
    expect(currentPath(tester), _addPath);
    expect(_fieldText(tester, _name), 'Kos Terpilih');
    expect(_fieldText(tester, _address), _matchAddress);
    expect(find.text('English text from the API'), findsNothing);
    expect(
      find.textContaining(
        RegExp(
          r'alamat.{0,80}(?:tidak|gagal|kedaluwarsa)|pilih ulang|cari ulang',
          caseSensitive: false,
        ),
        findRichText: true,
      ),
      findsWidgets,
    );
    await expectMeetsA11yGuidelines(tester);
    await _typeAddress(tester, _manualAddress);
    await tapVisible(tester, find.text(_save));

    expect(backend.writes.last['address'], _manualAddress);
    expect(backend.writes.last['addressPlaceId'], isNull);
    expect(_unverified, findsWidgets);
  });

  for (final verified in [false, true]) {
    testWidgets(
      'an existing ${verified ? 'matched' : 'manual'} address stays editable',
      (tester) async {
        final backend = _Backend(existing: true, verified: verified)
          ..search = (_) => _lookupResult(hasMatch: false);
        await _open(tester, backend, _detailPath);

        expect(
          find.text(verified ? _matchAddress : _manualAddress),
          findsOneWidget,
        );
        expect(verified ? _verified : _unverified, findsWidgets);
        goTo(tester, _editPath);
        await tester.pumpAndSettle();

        expect(
          _fieldText(tester, _address),
          verified ? _matchAddress : _manualAddress,
        );
        const changed = 'Jalan baru tanpa nomor, Bandung';
        await _typeAddress(tester, changed);
        await tapVisible(tester, find.text(_edit));

        expect(backend.writes.single['address'], changed);
        expect(backend.writes.single['addressPlaceId'], isNull);
        expect(find.text(changed), findsOneWidget);
        expect(_unverified, findsWidgets);
      },
    );
  }
}
