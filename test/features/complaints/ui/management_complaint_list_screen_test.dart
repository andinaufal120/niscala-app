import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/features/complaints/ui/management_complaint_detail_screen.dart';
import 'package:niscala/features/complaints/ui/management_complaint_list_screen.dart';
import 'package:niscala/features/properties/data/property_repository.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import 'complaint_ui_helpers.dart';

const _roles = [UserRole.owner, UserRole.manager];

/// Six complaints in the order the API returns them (urgency, then time), which
/// is deliberately not the order of their ids:
/// - c3 new, AI high urgency, Dewi room 12,
/// - c1 in progress, AI medium urgency, Budi room 08,
/// - c6 new, classified by hand (low urgency),
/// - c2 new, still being classified,
/// - c5 new, AI result withheld (no subscription),
/// - c4 done, not classified.
List<Complaint> _sample() => [
  makeComplaint(
    id: 'c3',
    description: 'Atap kamar mandi bocor deras.',
    tenantName: 'Dewi Lestari',
    roomNumber: '12',
    classification: makeComplaintClassification(
      category: 'Pipa dan air',
      urgency: ComplaintUrgency.high,
      suggestedAction: 'Panggil tukang ledeng.',
    ),
  ),
  makeComplaint(
    id: 'c1',
    description: 'Lampu kamar sering mati.',
    status: ComplaintStatus.inProgress,
    classification: makeComplaintClassification(
      category: 'Listrik',
      urgency: ComplaintUrgency.medium,
    ),
  ),
  makeComplaint(
    id: 'c6',
    description: 'Cat dinding mengelupas.',
    tenantName: 'Rina Putri',
    roomNumber: '15',
    classification: makeComplaintClassification(
      category: 'Bangunan',
      urgency: ComplaintUrgency.low,
      classifiedByName: 'Siti Pemilik',
    ),
  ),
  makeComplaint(
    id: 'c2',
    description: 'Pintu kamar sulit dikunci.',
    tenantName: 'Sari Wulandari',
    roomNumber: '09',
    classificationState: ComplaintClassificationState.classifying,
  ),
  makeComplaint(
    id: 'c5',
    description: 'Kipas angin berisik.',
    tenantName: 'Tono',
    roomNumber: '10',
    classificationWithheld: true,
  ),
  makeComplaint(
    id: 'c4',
    description: 'Jendela berderit saat dibuka.',
    status: ComplaintStatus.done,
    tenantName: 'Wati',
    roomNumber: '11',
    classificationState: ComplaintClassificationState.notClassified,
  ),
];

const _order = [
  'Atap kamar mandi bocor deras.',
  'Lampu kamar sering mati.',
  'Cat dinding mengelupas.',
  'Pintu kamar sulit dikunci.',
  'Kipas angin berisik.',
  'Jendela berderit saat dibuka.',
];

FakeComplaintRepository _repo([List<Complaint>? complaints]) =>
    FakeComplaintRepository(complaints: complaints ?? _sample());

Future<void> _open(
  WidgetTester tester,
  FakeComplaintRepository repo, {
  UserRole role = UserRole.owner,
  bool settle = true,
  bool largeText = false,
  FakePropertyRepository? properties,
}) => pumpComplaintApp(
  tester,
  repo,
  role: role,
  properties: properties,
  settle: settle,
  largeText: largeText,
);

Future<void> _showAll(WidgetTester tester) async {
  final chip = filterChip('Semua');
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

Finder _filterDecorator(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is LabeledField && widget.label == label,
  ),
  matching: find.byType(InputDecorator),
);

FocusNode _filterFocus(WidgetTester tester, String label) =>
    Focus.of(tester.element(_filterDecorator(label)), createDependency: false);

void main() {
  group('header', () {
    for (final role in _roles) {
      testWidgets('a $role sees the list titled Keluhan', (tester) async {
        final repo = _repo();
        await _open(tester, repo, role: role);

        expect(find.byType(ManagementComplaintListScreen), findsOneWidget);
        expect(headerTitle('Keluhan'), findsOneWidget);
        expect(currentPath(tester), '/keluhan');
        expect(repo.listCalls, 1);
      });
    }
  });

  group('loading and failure', () {
    testWidgets('shows a progress indicator labelled Memuat while loading', (
      tester,
    ) async {
      final repo = _repo()..listScript.gate = Completer<void>();
      await _open(tester, repo, settle: false);

      expectLoading(tester);
      expect(find.text(_order.first), findsNothing);
      expect(find.byType(EmptyState), findsNothing);
    });

    testWidgets('shows the complaints once loading finishes', (tester) async {
      final gate = Completer<void>();
      final repo = _repo()..listScript.gate = gate;
      await _open(tester, repo, settle: false);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text(_order.first), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows the Indonesian message of the failure and a retry', (
      tester,
    ) async {
      final repo = _repo()..listScript.always = const ApiFailure.network();
      await _open(tester, repo);

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text(messageOfCode('NETWORK_ERROR')), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text(_order.first), findsNothing);
    });

    testWidgets('a forbidden response shows its Indonesian message', (
      tester,
    ) async {
      final repo = _repo()
        ..listScript.always = const ApiFailure(code: 'FORBIDDEN');
      await _open(tester, repo);

      expect(find.text(messageOfCode('FORBIDDEN')), findsOneWidget);
    });

    testWidgets('shows the generic message for an unknown code', (
      tester,
    ) async {
      final repo = _repo()
        ..listScript.always = const ApiFailure(code: 'SOMETHING_NEW');
      await _open(tester, repo);

      expect(find.text('Terjadi kesalahan. Coba lagi.'), findsOneWidget);
    });

    testWidgets('Coba lagi loads the complaints again', (tester) async {
      final repo = _repo()..listScript.queue.add(const ApiFailure.network());
      await _open(tester, repo);
      expect(repo.listCalls, 1);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(repo.listCalls, 2);
      expect(find.byType(ErrorView), findsNothing);
      expect(find.text(_order.first), findsOneWidget);
    });

    testWidgets('keeps showing the failure when the retry fails too', (
      tester,
    ) async {
      final repo = _repo()
        ..listScript.always = const ApiFailure(code: 'INTERNAL_ERROR');
      await _open(tester, repo);

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();

      expect(find.text(messageOfCode('INTERNAL_ERROR')), findsOneWidget);
      expect(repo.listCalls, 2);
    });
  });

  group('empty', () {
    for (final role in _roles) {
      testWidgets('a $role sees an explanatory empty state', (tester) async {
        await _open(tester, _repo([]), role: role);

        expect(find.byType(EmptyState), findsOneWidget);
        expect(find.byType(ErrorView), findsNothing);
      });
    }

    testWidgets('offers no way to add a complaint', (tester) async {
      await _open(tester, _repo([]));

      expect(find.text('Ajukan Keluhan'), findsNothing);
      expect(actionButtons(), findsNothing);
    });

    testWidgets('shows no filter chips without any complaint', (tester) async {
      await _open(tester, _repo([]));

      expect(filterChip('Semua'), findsNothing);
    });
  });

  group('rows', () {
    const longDescription =
        'Atap bocor.\nAir menetes.\nLantai basah.\nMohon bantuan.';

    RenderParagraph descriptionParagraph(
      WidgetTester tester, [
      String text = longDescription,
    ]) => tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

    bool paintsWord(RenderParagraph paragraph, String word) {
      final start = longDescription.indexOf(word);
      return paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + word.length),
          )
          .isNotEmpty;
    }

    Future<void> revealComplaint(WidgetTester tester, Finder target) async {
      await tester.scrollUntilVisible(
        target,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows a three-line preview and opens the full complaint', (
      tester,
    ) async {
      await _open(tester, _repo([makeComplaint(description: longDescription)]));

      final paragraph = descriptionParagraph(tester);
      expect(paintsWord(paragraph, 'Lantai'), isTrue);
      expect(paintsWord(paragraph, 'Mohon'), isFalse);
      expect(
        semanticsLabelOf(tester, longDescription),
        contains(longDescription),
      );

      await tester.tap(find.text(longDescription));
      await tester.pumpAndSettle();
      expect(find.byType(ManagementComplaintDetailScreen), findsOneWidget);
      expect(find.text(longDescription), findsOneWidget);
    });

    for (final scale in [1.3, 2.0]) {
      testWidgets('shows the full complaint in the row at $scale text size', (
        tester,
      ) async {
        await _open(
          tester,
          _repo([
            makeComplaint(
              description: longDescription,
              classification: makeComplaintClassification(
                category: 'Bangunan',
                urgency: ComplaintUrgency.high,
              ),
            ),
          ]),
          largeText: true,
        );
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpAndSettle();
        await revealComplaint(tester, find.text(longDescription));

        expect(paintsWord(descriptionParagraph(tester), 'bantuan.'), isTrue);
        final previewTop = topOf(tester, find.text(longDescription));
        expect(topOf(tester, statusBadge('Baru')), lessThan(previewTop));
        expect(topOf(tester, statusBadge('Tinggi')), lessThan(previewTop));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Tab keeps triage visible on a long complaint', (tester) async {
      final description = List.filled(10, longDescription).join(' ');
      await _open(
        tester,
        _repo([
          makeComplaint(
            id: 'c1',
            description: description,
            classification: makeComplaintClassification(
              category: 'Bangunan',
              urgency: ComplaintUrgency.high,
            ),
          ),
          makeComplaint(id: 'c2', roomNumber: '09', tenantName: 'Dewi'),
        ]),
        largeText: true,
      );
      _filterFocus(tester, 'Urgensi klasifikasi').requestFocus();
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final firstRow = find.text('Kamar 08 · Budi Santoso');
      expect(Focus.of(tester.element(firstRow)).hasPrimaryFocus, isTrue);
      expect(statusBadge('Tinggi').hitTestable(), findsOneWidget);
      expect(find.text('Kamar 09 · Dewi'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final nextRow = find.text('Kamar 09 · Dewi');
      expect(nextRow.hitTestable(), findsOneWidget);
      expect(Focus.of(tester.element(nextRow)).hasPrimaryFocus, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(firstRow)).hasPrimaryFocus, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(
        _filterFocus(tester, 'Urgensi klasifikasi').hasPrimaryFocus,
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/keluhan/c2');
    });

    testWidgets('Tab from a distant last complaint focuses the first filter', (
      tester,
    ) async {
      final focusManager = FocusManager.instance;
      final originalStrategy = focusManager.highlightStrategy;
      addTearDown(() => focusManager.highlightStrategy = originalStrategy);
      focusManager.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
      const paragraph =
          'Atap kamar mandi bocor saat hujan. Air mengalir sampai pintu kamar '
          'dan lantai menjadi licin. Mohon periksa talang di atas kamar mandi. '
          'Ember sudah penuh dua kali sejak pagi. Akhir laporan. ';
      await _open(
        tester,
        _repo([
          makeComplaint(
            id: 'c1',
            description: paragraph * 10,
            classification: makeComplaintClassification(
              category: 'Bangunan',
              urgency: ComplaintUrgency.high,
            ),
          ),
          makeComplaint(
            id: 'c2',
            description: 'Pintu rusak.',
            roomNumber: '09',
            tenantName: 'Dewi',
          ),
        ]),
        largeText: true,
      );
      final firstFilter = find.text('Aktif');
      Focus.of(tester.element(firstFilter)).requestFocus();
      await tester.pumpAndSettle();

      for (var i = 0; i < 8; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      final firstHeading = find.text('Kamar 08 · Budi Santoso');
      expect(Focus.of(tester.element(firstHeading)).hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lastHeading = find.text('Kamar 09 · Dewi');
      expect(lastHeading.hitTestable(), findsOneWidget);
      expect(Focus.of(tester.element(lastHeading)).hasPrimaryFocus, isTrue);
      expect(find.text('Aktif', skipOffstage: false), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(firstFilter.hitTestable(), findsOneWidget);
      expect(Focus.of(tester.element(firstFilter)).hasPrimaryFocus, isTrue);
    });

    for (final backwards in [false, true]) {
      final key = backwards ? 'Shift+Tab' : 'Tab';
      testWidgets('$key restores filters after reading the only row', (
        tester,
      ) async {
        final description = List.filled(10, longDescription).join(' ');
        await _open(
          tester,
          _repo([makeComplaint(description: description)]),
          largeText: true,
        );
        final urgencyFilter = find.text('Semua urgensi');
        _filterFocus(tester, 'Urgensi klasifikasi').requestFocus();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        final firstRow = find.text('Kamar 08 · Budi Santoso');
        final focus = Focus.of(tester.element(firstRow));
        expect(focus.hasPrimaryFocus, isTrue);
        final scroll = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        final position = scroll.position;
        position.jumpTo(position.pixels + position.viewportDimension * 1.8);
        await tester.pumpAndSettle();
        expect(urgencyFilter, findsNothing);
        expect(focus.hasPrimaryFocus, isTrue);

        if (backwards) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        if (backwards) {
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        }
        await tester.pumpAndSettle();

        final filter = backwards ? urgencyFilter : find.text('Aktif');
        expect(filter.hitTestable(), findsOneWidget);
        final filterFocus = backwards
            ? _filterFocus(tester, 'Urgensi klasifikasi')
            : Focus.of(tester.element(filter));
        expect(filterFocus.hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('Shift+Tab from the first filter reaches the last complaint', (
      tester,
    ) async {
      final description = List.filled(10, longDescription).join(' ');
      await _open(
        tester,
        _repo([
          makeComplaint(id: 'c1', description: description),
          makeComplaint(id: 'c2', roomNumber: '09', tenantName: 'Dewi'),
        ]),
        largeText: true,
      );
      final lastHeading = find.text('Kamar 09 · Dewi');
      expect(lastHeading, findsNothing);
      Focus.of(tester.element(find.text('Aktif'))).requestFocus();
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(lastHeading.hitTestable(), findsOneWidget);
      expect(Focus.of(tester.element(lastHeading)).hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(currentPath(tester), '/keluhan/c2');
    });

    testWidgets('Tab from the last complaint reveals the mounted filter', (
      tester,
    ) async {
      final description = List.filled(10, longDescription).join(' ');
      await _open(
        tester,
        _repo([makeComplaint(description: description)]),
        largeText: true,
      );
      tester.view.physicalSize = const Size(1080, 3000);
      await tester.pumpAndSettle();
      final firstFilter = find.text('Aktif', skipOffstage: false);
      final lastHeading = find.text('Kamar 08 · Budi Santoso');
      final scrollable = find.byType(Scrollable).first;
      final position = tester.state<ScrollableState>(scrollable).position;
      final filterBottom =
          position.pixels +
          tester.getBottomLeft(firstFilter).dy -
          tester.getTopLeft(scrollable).dy;
      await revealComplaint(tester, lastHeading);
      final headingFocus = Focus.of(tester.element(lastHeading));
      headingFocus.requestFocus();
      await tester.pumpAndSettle();

      // Put the first filter just above the viewport, still mounted.
      position.jumpTo(filterBottom + 24);
      await tester.pumpAndSettle();
      expect(headingFocus.hasPrimaryFocus, isTrue);
      expect(lastHeading.hitTestable(), findsOneWidget);
      expect(firstFilter, findsOneWidget);
      expect(firstFilter.hitTestable(), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(Focus.of(tester.element(firstFilter)).hasPrimaryFocus, isTrue);
      expect(firstFilter.hitTestable(), findsOneWidget);
    });

    testWidgets(
      'Tab from the last complaint reveals the first filter sideways',
      (tester) async {
        await _open(tester, _repo([makeComplaint()]), largeText: true);
        final firstFilter = find.text('Aktif');
        final withdrawnFilter = find.text('Ditarik');
        final heading = find.text('Kamar 08 · Budi Santoso');
        final firstFocus = Focus.of(tester.element(firstFilter));
        firstFocus.requestFocus();
        await tester.pumpAndSettle();

        for (var i = 0; i < 5; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        expect(
          Focus.of(tester.element(withdrawnFilter)).hasPrimaryFocus,
          isTrue,
        );
        expect(withdrawnFilter.hitTestable(), findsOneWidget);
        expect(firstFilter.hitTestable(), findsNothing);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_filterFocus(tester, 'Properti').hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          _filterFocus(tester, 'Urgensi klasifikasi').hasPrimaryFocus,
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(Focus.of(tester.element(heading)).hasPrimaryFocus, isTrue);
        expect(heading.hitTestable(), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(firstFocus.hasPrimaryFocus, isTrue);
        expect(firstFilter.hitTestable(), findsOneWidget);
      },
    );

    testWidgets('Shift+Tab reveals the mounted last complaint header', (
      tester,
    ) async {
      await _open(
        tester,
        _repo([
          makeComplaint(id: 'c1', tenantName: 'Adi'),
          makeComplaint(id: 'c2', tenantName: 'Dewi'),
        ]),
        largeText: true,
      );
      tester.view.physicalSize = const Size(1080, 4800);
      await tester.pumpAndSettle();
      final lastHeading = find.text('Kamar 08 · Dewi', skipOffstage: false);
      final firstFilter = find.text('Aktif', skipOffstage: false);
      final scrollable = find.byType(Scrollable).first;
      Focus.of(tester.element(firstFilter)).requestFocus();
      await tester.pumpAndSettle();

      // Shrink the viewport enough to leave the last header mounted just
      // beyond its bottom edge.
      final bottom = tester.getBottomLeft(scrollable).dy;
      final headingTop = tester.getTopLeft(lastHeading).dy;
      final size = tester.view.physicalSize;
      tester.view.physicalSize = Size(
        size.width,
        size.height - (bottom - headingTop + 24) * tester.view.devicePixelRatio,
      );
      await tester.pumpAndSettle();
      expect(firstFilter.hitTestable(), findsOneWidget);
      expect(lastHeading, findsOneWidget);
      expect(lastHeading.hitTestable(), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();

      expect(Focus.of(tester.element(lastHeading)).hasPrimaryFocus, isTrue);
      expect(lastHeading.hitTestable(), findsOneWidget);
    });

    testWidgets('a newer Tab cancels the pending reverse wrap', (tester) async {
      final description = List.filled(10, longDescription).join(' ');
      await _open(
        tester,
        _repo([
          makeComplaint(id: 'c1', description: description),
          makeComplaint(id: 'c2', roomNumber: '09', tenantName: 'Dewi'),
        ]),
        largeText: true,
      );
      expect(find.text('Kamar 09 · Dewi'), findsNothing);
      Focus.of(tester.element(find.text('Aktif'))).requestFocus();
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final chip = find.widgetWithText(ChoiceChip, 'Semua');
      expect(chip.hitTestable(), findsOneWidget);
      final label = find.descendant(of: chip, matching: find.text('Semua'));
      expect(Focus.of(tester.element(label)).hasPrimaryFocus, isTrue);
    });

    testWidgets('Tab reveals the next header after scrolling below it', (
      tester,
    ) async {
      final description = List.filled(10, longDescription).join(' ');
      await _open(
        tester,
        _repo([
          makeComplaint(id: 'c1', description: description, tenantName: 'Adi'),
          makeComplaint(id: 'c2', description: description, tenantName: 'Dewi'),
        ]),
        largeText: true,
      );
      tester.view.physicalSize = const Size(1620, 1920);
      await tester.pumpAndSettle();

      final firstHeading = find.text('Kamar 08 · Adi');
      final nextHeading = find.text('Kamar 08 · Dewi');
      final focus = Focus.of(tester.element(firstHeading));
      focus.requestFocus();
      await tester.pumpAndSettle();
      final firstCard = find.ancestor(
        of: firstHeading,
        matching: find.byType(Card),
      );
      final scrollable = find.byType(Scrollable).first;
      final position = tester.state<ScrollableState>(scrollable).position;
      final viewportTop = tester.getTopLeft(scrollable).dy;
      position.jumpTo(
        position.pixels + tester.getBottomLeft(firstCard).dy - viewportTop - 10,
      );
      await tester.pumpAndSettle();
      position.jumpTo(
        position.pixels +
            tester.getBottomLeft(nextHeading).dy -
            viewportTop +
            10,
      );
      await tester.pumpAndSettle();

      expect(nextHeading.hitTestable(), findsNothing);
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(Focus.of(tester.element(nextHeading)).hasPrimaryFocus, isTrue);
      expect(nextHeading.hitTestable(), findsOneWidget);
    });

    testWidgets(
      'the last line of a long enlarged complaint scrolls into view',
      (tester) async {
        const lastLine = 'Akhir.';
        final description =
            '${List.filled(12, longDescription).join('\n')}\n$lastLine';
        await _open(
          tester,
          _repo([makeComplaint(description: description)]),
          largeText: true,
        );
        await revealComplaint(tester, find.text(description));

        bool lastLineIsVisible() {
          final paragraph = descriptionParagraph(tester, description);
          final box = paragraph
              .getBoxesForSelection(
                TextSelection(
                  baseOffset: description.length - lastLine.length,
                  extentOffset: description.length,
                ),
              )
              .single;
          return tester
              .hitTestOnBinding(paragraph.localToGlobal(box.toRect().center))
              .path
              .any((entry) => entry.target == paragraph);
        }

        expect(lastLineIsVisible(), isFalse);
        final scroll = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(lastLineIsVisible(), isTrue);
      },
    );

    testWidgets('a short enlarged description has a 48 dp tap target', (
      tester,
    ) async {
      const description = 'Pintu rusak.';
      await _open(
        tester,
        _repo([makeComplaint(description: description)]),
        largeText: true,
      );
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      await tester.pumpAndSettle();

      final target = find.ancestor(
        of: find.text(description),
        matching: find.byType(InkWell),
      );
      await revealComplaint(tester, target);
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.byType(ManagementComplaintDetailScreen), findsOneWidget);
    });

    testWidgets('shows every complaint in the order returned', (tester) async {
      await _open(tester, _repo());
      await _showAll(tester);

      for (final text in _order) {
        expect(find.text(text), findsOneWidget);
      }
      for (var i = 0; i < _order.length - 1; i++) {
        expect(
          topOf(tester, find.text(_order[i])),
          lessThan(topOf(tester, find.text(_order[i + 1]))),
          reason: '${_order[i]} should come before ${_order[i + 1]}',
        );
      }
    });

    testWidgets('does not sort the complaints again', (tester) async {
      final reversed = _sample().reversed.toList();
      await _open(tester, _repo(reversed));
      await _showAll(tester);

      expect(
        topOf(tester, find.text(_order.last)),
        lessThan(topOf(tester, find.text(_order.first))),
      );
    });

    testWidgets('shows the room, tenant, property and date of each row', (
      tester,
    ) async {
      await _open(tester, _repo());

      expect(find.textContaining('12'), findsWidgets);
      expect(find.textContaining('Dewi Lestari'), findsOneWidget);
      expect(find.textContaining('Kos Melati'), findsWidgets);
      expect(find.textContaining('18 Okt 2026'), findsWidgets);
    });

    testWidgets('an AI classified row shows category and urgency', (
      tester,
    ) async {
      await _open(tester, _repo());

      expect(find.text('Pipa dan air'), findsOneWidget);
      expect(statusBadge('Tinggi'), findsOneWidget);
      expect(find.text('Listrik'), findsOneWidget);
      expect(statusBadge('Sedang'), findsOneWidget);
    });

    testWidgets('a manually classified row shows category and urgency', (
      tester,
    ) async {
      await _open(tester, _repo());

      expect(find.text('Bangunan'), findsOneWidget);
      expect(statusBadge('Rendah'), findsOneWidget);
    });

    testWidgets('an unclassified row shows its state instead', (tester) async {
      await _open(tester, _repo());
      await _showAll(tester);

      expect(statusBadge('Sedang Diklasifikasi'), findsOneWidget);
      expect(statusBadge('Belum Diklasifikasi'), findsOneWidget);
    });

    testWidgets('a row waiting for classification shows that state', (
      tester,
    ) async {
      await _open(
        tester,
        _repo([
          makeComplaint(
            classificationState:
                ComplaintClassificationState.awaitingClassification,
          ),
        ]),
      );

      expect(statusBadge('Menunggu Klasifikasi'), findsOneWidget);
    });

    testWidgets('shows the status of each complaint as text', (tester) async {
      await _open(tester, _repo());
      await _showAll(tester);

      expect(statusBadge('Baru'), findsNWidgets(4));
      expect(statusBadge('Diproses'), findsOneWidget);
      expect(statusBadge('Selesai'), findsOneWidget);
    });

    testWidgets(
      'a withheld row shows the subscription note, not the AI result',
      (tester) async {
        await _open(
          tester,
          _repo([
            makeComplaint(
              classificationWithheld: true,
              classificationState: null,
            ),
          ]),
        );

        expect(subscriptionNote(), findsOneWidget);
        for (final label in ['Rendah', 'Sedang', 'Tinggi']) {
          expect(statusBadge(label), findsNothing);
        }
      },
    );

    testWidgets('a withheld row does not show a classification state', (
      tester,
    ) async {
      await _open(tester, _repo([makeComplaint(classificationWithheld: true)]));

      expect(statusBadge('Sedang Diklasifikasi'), findsNothing);
      expect(statusBadge('Menunggu Klasifikasi'), findsNothing);
      expect(statusBadge('Belum Diklasifikasi'), findsNothing);
    });

    testWidgets(
      'a manual classification is still shown beside a withheld one',
      (tester) async {
        await _open(tester, _repo());

        expect(find.text('Bangunan'), findsOneWidget);
        expect(subscriptionNote(), findsOneWidget);
      },
    );

    testWidgets('a list without a withheld row shows no subscription note', (
      tester,
    ) async {
      await _open(tester, _repo([_sample().first]));

      expect(subscriptionNote(), findsNothing);
    });

    testWidgets('reads each complaint as a single merged item', (tester) async {
      await _open(tester, _repo());

      final label = semanticsLabelOf(tester, 'Atap kamar mandi bocor deras.');
      expect(label, contains('Atap kamar mandi bocor deras.'));
      expect(label, contains('Dewi Lestari'));
      expect(label, contains('12'));
      expect(label, contains('Baru'));
      expect(label, contains('Pipa dan air'));
      expect(label, contains('Tinggi'));
      expect(label, isNot(contains('Lampu kamar sering mati.')));
    });

    testWidgets('large text merges triage and description into one action', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await _open(tester, _repo([_sample().first]), largeText: true);

        final description = find.text('Atap kamar mandi bocor deras.');
        final row = find.ancestor(
          of: description,
          matching: find.byType(MergeSemantics),
        );
        await revealComplaint(tester, row);
        final data = tester.getSemantics(row).getSemanticsData();
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        expect(
          data.label,
          stringContainsInOrder([
            'Kamar 12 · Dewi Lestari',
            'Baru',
            'Pipa dan air',
            'Tinggi',
            'Atap kamar mandi bocor deras.',
          ]),
        );
        await expectMeetsA11yGuidelines(tester);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('the merged reading of a withheld row has the note', (
      tester,
    ) async {
      await _open(tester, _repo());

      final label = semanticsLabelOf(tester, 'Kipas angin berisik.');
      expect(label, contains('langganan'));
    });

    testWidgets('tapping a complaint opens its detail', (tester) async {
      await _open(tester, _repo());

      await tester.tap(find.text('Lampu kamar sering mati.'));
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/keluhan/c1');
      final detail = tester.widget<ManagementComplaintDetailScreen>(
        find.byType(ManagementComplaintDetailScreen),
      );
      expect(detail.complaintId, 'c1');
    });

    testWidgets('Kembali on the detail returns to the list', (tester) async {
      await _open(tester, _repo());
      await tester.tap(find.text('Lampu kamar sering mati.'));
      await tester.pumpAndSettle();

      await pressBack(tester);

      expect(currentPath(tester), '/keluhan');
      expect(find.byType(ManagementComplaintListScreen), findsOneWidget);
    });
  });

  group('filter', () {
    testWidgets(
      'offers active, all, and individual status filters in the body',
      (tester) async {
        await _open(tester, _repo());

        for (final label in [
          'Aktif',
          'Semua',
          'Baru',
          'Diproses',
          'Selesai',
          'Ditarik',
        ]) {
          expect(filterChip(label), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(ScreenHeader),
              matching: filterChip(label),
            ),
            findsNothing,
          );
        }
      },
    );

    for (final role in _roles) {
      testWidgets('defaults to active complaints across properties for $role', (
        tester,
      ) async {
        const withdrawn = 'Kran sudah diperbaiki, keluhan ditarik.';
        final repo = _repo([
          ..._sample(),
          makeComplaint(
            id: 'c7',
            description: withdrawn,
            status: ComplaintStatus.done,
            withdrawnAt: DateTime.utc(2026, 10, 20),
          ),
        ]);
        await _open(tester, repo, role: role);

        expect(find.text('Semua properti'), findsOneWidget);
        expectChipSelected(tester, 'Aktif', selected: true);
        for (final label in [
          'Semua',
          'Baru',
          'Diproses',
          'Selesai',
          'Ditarik',
        ]) {
          expectChipSelected(tester, label, selected: false);
        }
        for (final description in _order.take(_order.length - 1)) {
          expect(find.text(description), findsOneWidget);
        }
        expect(find.text(_order.last), findsNothing);
        expect(find.text(withdrawn), findsNothing);

        await _showAll(tester);

        expect(find.text(_order.last), findsOneWidget);
        expect(find.text(withdrawn), findsOneWidget);
        expect(statusBadge('Ditarik'), findsOneWidget);
        expect(repo.listCalls, 1);
      });
    }

    testWidgets('every chip is at least 48 dp', (tester) async {
      await _open(tester, _repo());

      for (final label in [
        'Aktif',
        'Semua',
        'Baru',
        'Diproses',
        'Selesai',
        'Ditarik',
      ]) {
        expectChipTargetSize(tester, label);
      }
    });

    testWidgets('a long selected property name stays visible at large text', (
      tester,
    ) async {
      const propertyName =
          'Kos Melati dengan bangunan utama dan paviliun belakang';
      final properties = FakePropertyRepository(
        properties: [makeProperty(name: propertyName)],
      );
      await _open(
        tester,
        _repo(),
        role: UserRole.manager,
        largeText: true,
        properties: properties,
      );

      await tapVisible(tester, find.text('Semua properti'));
      await tester.tap(find.text(propertyName).last);
      await tester.pumpAndSettle();

      final selectedProperty = find.descendant(
        of: find.byType(DropdownButtonFormField<String?>),
        matching: find.text(propertyName),
      );
      expect(selectedProperty, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(selectedProperty);
      final finalWordStart = propertyName.lastIndexOf('belakang');
      final finalWordBoxes = paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: finalWordStart,
          extentOffset: propertyName.length,
        ),
      );
      expect(finalWordBoxes, isNotEmpty);
      expect(finalWordBoxes.last.top, greaterThan(0));
      expect(
        finalWordBoxes.last.bottom,
        lessThanOrEqualTo(paragraph.size.height),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'clearing a failed property query preserves its urgency filter',
      (tester) async {
        final properties = FakePropertyRepository(properties: [makeProperty()]);
        final repo = _repo();
        await _open(tester, repo, properties: properties);
        final property = _filterDecorator('Properti');
        final urgency = _filterDecorator('Urgensi klasifikasi');

        await tester.tap(urgency);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tinggi').hitTestable().last);
        await tester.pumpAndSettle();
        expect(find.text('Atap kamar mandi bocor deras.'), findsOneWidget);

        final gate = Completer<void>();
        repo.listScript
          ..gate = gate
          ..queue.add(const ApiFailure.network());
        await tester.tap(property);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kos Melati').hitTestable().last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(
          repo.listQueries,
          contains((
            propertyId: 'p1',
            urgency: ComplaintUrgency.high,
            status: null,
          )),
        );
        expect(property.hitTestable(), findsOneWidget);
        expect(urgency.hitTestable(), findsOneWidget);

        await tester.tap(property);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Semua properti').hitTestable(), findsWidgets);
        await tester.tap(find.text('Kos Melati').hitTestable().last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        repo.listScript.gate = null;
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.text('Coba lagi'), findsOneWidget);
        expect(property.hitTestable(), findsOneWidget);
        expect(urgency.hitTestable(), findsOneWidget);

        await tester.tap(property);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Semua properti').hitTestable().last);
        await tester.pumpAndSettle();

        expect(find.text('Coba lagi'), findsNothing);
        expect(find.text('Atap kamar mandi bocor deras.'), findsOneWidget);
        expect(find.text('Lampu kamar sering mati.'), findsNothing);
      },
    );

    testWidgets('clears a removed property filter and keeps urgency', (
      tester,
    ) async {
      final properties = FakePropertyRepository(properties: [makeProperty()]);
      await _open(
        tester,
        _repo(),
        role: UserRole.manager,
        properties: properties,
      );

      await tester.tap(find.text('Semua properti'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kos Melati').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Semua urgensi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tinggi').last);
      await tester.pumpAndSettle();
      expect(find.text('Atap kamar mandi bocor deras.'), findsOneWidget);
      expect(find.text('Lampu kamar sering mati.'), findsNothing);

      properties.properties.clear();
      containerOf(tester).invalidate(propertyListProvider);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Semua properti'), findsOneWidget);
      expect(find.text('Tinggi'), findsAtLeastNWidgets(1));
      expect(find.text('Atap kamar mandi bocor deras.'), findsOneWidget);
      expect(find.text('Lampu kamar sering mati.'), findsNothing);
    });

    testWidgets('Baru shows only the new complaints, in order', (tester) async {
      await _open(tester, _repo());

      await tester.tap(filterChip('Baru'));
      await tester.pumpAndSettle();

      expect(find.text('Atap kamar mandi bocor deras.'), findsOneWidget);
      expect(find.text('Cat dinding mengelupas.'), findsOneWidget);
      expect(find.text('Pintu kamar sulit dikunci.'), findsOneWidget);
      expect(find.text('Kipas angin berisik.'), findsOneWidget);
      expect(find.text('Lampu kamar sering mati.'), findsNothing);
      expect(find.text('Jendela berderit saat dibuka.'), findsNothing);
      expect(
        topOf(tester, find.text('Atap kamar mandi bocor deras.')),
        lessThan(topOf(tester, find.text('Cat dinding mengelupas.'))),
      );
      expectChipSelected(tester, 'Baru', selected: true);
      expectChipSelected(tester, 'Semua', selected: false);
    });

    testWidgets('Diproses shows only the complaints in progress', (
      tester,
    ) async {
      await _open(tester, _repo());

      await tester.tap(filterChip('Diproses'));
      await tester.pumpAndSettle();

      expect(find.text('Lampu kamar sering mati.'), findsOneWidget);
      expect(find.text('Atap kamar mandi bocor deras.'), findsNothing);
      expect(find.text('Jendela berderit saat dibuka.'), findsNothing);
    });

    testWidgets('Selesai shows only the done complaints', (tester) async {
      await _open(tester, _repo());

      await tester.tap(filterChip('Selesai'));
      await tester.pumpAndSettle();

      expect(find.text('Jendela berderit saat dibuka.'), findsOneWidget);
      expect(find.text('Atap kamar mandi bocor deras.'), findsNothing);
      expect(find.text('Lampu kamar sering mati.'), findsNothing);
    });

    testWidgets('Semua brings every complaint back', (tester) async {
      await _open(tester, _repo());
      await tester.tap(filterChip('Selesai'));
      await tester.pumpAndSettle();

      await tester.tap(filterChip('Semua'));
      await tester.pumpAndSettle();

      for (final text in _order) {
        expect(find.text(text), findsOneWidget);
      }
      expectChipSelected(tester, 'Semua', selected: true);
    });

    testWidgets('filtering updates in place without loading again', (
      tester,
    ) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.tap(filterChip('Baru'));
      await tester.pumpAndSettle();
      await tester.tap(filterChip('Selesai'));
      await tester.pumpAndSettle();

      expect(repo.listCalls, 1);
      expect(currentPath(tester), '/keluhan');
    });

    testWidgets('explains an empty filter result and keeps the chips', (
      tester,
    ) async {
      await _open(
        tester,
        _repo([
          makeComplaint(
            classificationState: ComplaintClassificationState.classifying,
          ),
        ]),
      );

      await tester.tap(filterChip('Selesai'));
      await tester.pumpAndSettle();

      expect(
        find.text('Keran air di kamar mandi bocor sejak kemarin.'),
        findsNothing,
      );
      expect(find.textContaining('Tidak ada keluhan'), findsOneWidget);
      expect(filterChip('Semua'), findsOneWidget);
    });
  });

  group('structure', () {
    testWidgets('is a tab root with a ScreenHeader and no app bar', (
      tester,
    ) async {
      await _open(tester, _repo());

      expect(find.byType(ScreenHeader), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ManagementComplaintListScreen),
          matching: find.byType(AppBar),
        ),
        findsNothing,
      );
    });

    testWidgets('announces the header title as the page heading', (
      tester,
    ) async {
      await _open(tester, _repo());

      final handle = tester.ensureSemantics();
      try {
        expect(
          tester.getSemantics(headerTitle('Keluhan')),
          isSemantics(isHeader: true),
        );
      } finally {
        handle.dispose();
      }
    });

    for (final role in _roles) {
      testWidgets('a $role gets a header with no action button', (
        tester,
      ) async {
        await _open(tester, _repo(), role: role);

        expect(
          find.descendant(of: find.byType(ScreenHeader), matching: anyButton()),
          findsNothing,
        );
      });
    }

    testWidgets('the header stays in place when the list scrolls', (
      tester,
    ) async {
      await _open(tester, _repo(), largeText: true);
      final before = tester.getRect(find.byType(ScreenHeader));

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byType(ScreenHeader)), before);
    });

    testWidgets('every complaint row is a card holding one complaint', (
      tester,
    ) async {
      await _open(tester, _repo());
      await _showAll(tester);

      expect(
        find.descendant(
          of: find.byType(ManagementComplaintListScreen),
          matching: find.byType(Card),
        ),
        findsNWidgets(_order.length),
      );
      for (final text in _order) {
        expect(
          find.ancestor(of: find.text(text), matching: find.byType(Card)),
          findsOneWidget,
        );
      }
    });

    testWidgets(
      'each card has a 16 dp radius, a divider border and no shadow',
      (tester) async {
        await _open(tester, _repo());

        expectCardLook(
          tester,
          find.descendant(
            of: find.byType(ManagementComplaintListScreen),
            matching: find.byType(Card),
          ),
        );
      },
    );

    testWidgets(
      'a card holds the room, tenant, status and classification of its row',
      (tester) async {
        await _open(tester, _repo());

        final card = find.ancestor(
          of: find.text('Atap kamar mandi bocor deras.'),
          matching: find.byType(Card),
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text('Kamar 12 · Dewi Lestari'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: statusBadge('Baru')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('Pipa dan air')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: statusBadge('Tinggi')),
          findsOneWidget,
        );
      },
    );

    testWidgets('a withheld card holds the subscription note', (tester) async {
      await _open(tester, _repo());

      final card = find.ancestor(
        of: find.text('Kipas angin berisik.'),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: card, matching: subscriptionNote()),
        findsOneWidget,
      );
    });
  });

  group('accessibility', () {
    final states = <String, FakeComplaintRepository Function()>{
      'loaded': _repo,
      'with a single complaint': () => _repo([_sample().first]),
      'withheld': () => _repo([_sample()[4]]),
      'empty': () => _repo([]),
      'failed': () => _repo()..listScript.always = const ApiFailure.network(),
    };

    for (final entry in states.entries) {
      for (final role in _roles) {
        testWidgets('meets the guidelines when ${entry.key} for a $role', (
          tester,
        ) async {
          await _open(tester, entry.value(), role: role);

          await expectMeetsA11yGuidelines(tester);
        });
      }

      testWidgets('fits at large text size when ${entry.key}', (tester) async {
        await _open(tester, entry.value(), largeText: true);

        expect(tester.takeException(), isNull);
      });
    }

    for (final label in ['Baru', 'Diproses', 'Selesai']) {
      testWidgets('meets the guidelines with the $label filter', (
        tester,
      ) async {
        await _open(tester, _repo());
        await tester.tap(filterChip(label));
        await tester.pumpAndSettle();

        await expectMeetsA11yGuidelines(tester);
      });
    }

    testWidgets('fits at large text size with the Baru filter', (tester) async {
      await _open(tester, _repo(), largeText: true);
      await tester.tap(filterChip('Baru'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('meets the guidelines when the filter matches nothing', (
      tester,
    ) async {
      await _open(
        tester,
        _repo([
          makeComplaint(
            classificationState: ComplaintClassificationState.classifying,
          ),
        ]),
      );
      await tester.tap(filterChip('Selesai'));
      await tester.pumpAndSettle();

      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('meets the guidelines while loading', (tester) async {
      final repo = _repo()..listScript.gate = Completer<void>();
      await _open(tester, repo, settle: false);

      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('fits at large text size while loading', (tester) async {
      final repo = _repo()..listScript.gate = Completer<void>();
      await _open(tester, repo, settle: false, largeText: true);

      expect(tester.takeException(), isNull);
    });
  });
}
