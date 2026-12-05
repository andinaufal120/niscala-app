import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide testWidgets;
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/features/rooms/ui/room_detail_screen.dart';
import 'package:niscala/features/rooms/ui/room_form_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/fields.dart';
import 'room_ui_helpers.dart';

/// Every test of this file reads semantics labels.
void testWidgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgetsWithSemantics(description, body);

const _number = 'Nomor kamar (wajib)';
const _conflict = ApiFailure(code: 'RESOURCE_VERSION_CONFLICT');
const _conflictMessage =
    'Data ini sudah diubah oleh pengguna lain. Perubahan Anda belum tersimpan.';

Room _room({int version = 3, String number = '08', int baseRate = 800000}) =>
    makeRoom(
      id: 'r1',
      number: number,
      baseRate: baseRate,
      version: version,
      facilities: ['ac'],
    );

Future<void> _pumpEdit(
  WidgetTester tester,
  FakeRoomRepository repo, {
  bool largeText = false,
}) => pumpRoomApp(
  tester,
  repo,
  path: '/properti/p1/kamar/r1/ubah',
  largeText: largeText,
);

Future<void> _submitEdit(WidgetTester tester) =>
    tapVisible(tester, find.text('Simpan Perubahan'));

void main() {
  group('the edit form sends the version it read', () {
    testWidgets('sends the version of the loaded room', (tester) async {
      final repo = FakeRoomRepository(rooms: [_room(version: 3)]);
      await _pumpEdit(tester, repo);

      await _submitEdit(tester);

      expect(repo.updatedVersions, [3]);
    });

    testWidgets('sends version 1 for a room at its first version', (
      tester,
    ) async {
      final repo = FakeRoomRepository(rooms: [_room(version: 1)]);
      await _pumpEdit(tester, repo);

      await _submitEdit(tester);

      expect(repo.updatedVersions, [1]);
    });

    testWidgets('sends a larger version unchanged', (tester) async {
      final repo = FakeRoomRepository(rooms: [_room(version: 7)]);
      await _pumpEdit(tester, repo);

      await _submitEdit(tester);

      expect(repo.updatedVersions, [7]);
    });

    testWidgets('sends the version together with the edited values', (
      tester,
    ) async {
      final repo = FakeRoomRepository(rooms: [_room(version: 4)]);
      await _pumpEdit(tester, repo);
      await typeInto(tester, _number, '12');

      await _submitEdit(tester);

      expect(repo.updated.single.id, 'r1');
      expect(repo.updated.single.input.number, '12');
      expect(repo.updatedVersions, [4]);
    });

    testWidgets('the add form sends no update', (tester) async {
      final repo = FakeRoomRepository(rooms: [_room()]);
      await pumpRoomApp(tester, repo, path: '/properti/p1/kamar/tambah');
      await typeInto(tester, _number, '20');
      await typeInto(tester, 'Tarif dasar per bulan (wajib)', '700000');

      await tapVisible(tester, find.text('Simpan Kamar'));

      expect(repo.updatedVersions, isEmpty);
      expect(repo.created, hasLength(1));
    });
  });

  group('a version conflict on edit', () {
    FakeRoomRepository conflictingRepo() {
      final repo = FakeRoomRepository(rooms: [_room(version: 3)]);
      repo.updateScript.queue.add(_conflict);
      return repo;
    }

    testWidgets('closes the form and returns to the room detail', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo());

      await _submitEdit(tester);

      expect(find.byType(RoomFormScreen), findsNothing);
      expect(find.byType(RoomDetailScreen), findsOneWidget);
      expect(currentPath(tester), '/properti/p1/kamar/r1');
    });

    testWidgets('shows the message in a banner on the screen it returns to', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo());

      await _submitEdit(tester);

      expect(find.text(_conflictMessage), findsOneWidget);
      expect(messageOfCode('RESOURCE_VERSION_CONFLICT'), _conflictMessage);
    });

    testWidgets('keeps the conflict visible until Tutup is tapped', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo());

      await _submitEdit(tester);
      final destination = currentPath(tester);
      await tester.pumpAndSettle(const Duration(minutes: 1));

      expect(find.text(_conflictMessage), findsOneWidget);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(find.text(_conflictMessage), findsNothing);
      expect(currentPath(tester), destination);
    });

    testWidgets('shows the message once and shows no success snack bar', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo());

      await _submitEdit(tester);

      expect(find.text(_conflictMessage), findsOneWidget);
      expect(snackBar('Perubahan tersimpan'), findsNothing);
    });

    testWidgets('sends the update once and does not retry', (tester) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo);

      await _submitEdit(tester);

      expect(repo.updated, hasLength(1));
      expect(repo.updatedVersions, [3]);
    });

    testWidgets('reloads the room and shows the changed data', (tester) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo);
      final loadsBefore = repo.getCalls;
      repo.rooms[0] = _room(version: 5, number: '11', baseRate: 950000);

      await _submitEdit(tester);

      expect(repo.getCalls, greaterThan(loadsBefore));
      expect(appBarTitle('Kamar 11'), findsOneWidget);
      expect(find.textContaining('Rp950.000'), findsOneWidget);
    });

    testWidgets(
      'a taller title after reload keeps the focused dismissal visible',
      (tester) async {
        final repo = conflictingRepo();
        await _pumpEdit(tester, repo, largeText: true);
        final reload = Completer<void>();
        repo.getScript.gate = reload;
        await _submitEdit(tester);
        tester.view.physicalSize = const Size(1080, 900);
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final dismiss = find.text('Tutup');
        expect(Focus.of(tester.element(dismiss)).hasPrimaryFocus, isTrue);
        expect(dismiss.hitTestable(), findsOneWidget);

        final initialBarHeight = tester.getSize(find.byType(AppBar)).height;
        const number = '112B';
        repo.rooms[0] = _room(version: 5, number: number);
        reload.complete();
        await tester.pumpAndSettle();

        expect(appBarTitle('Kamar $number'), findsOneWidget);
        expect(
          tester.getSize(find.byType(AppBar)).height,
          greaterThan(initialBarHeight),
        );
        expect(Focus.of(tester.element(dismiss)).hasPrimaryFocus, isTrue);
        expect(dismiss.hitTestable(), findsOneWidget);
      },
    );

    for (final control in [_conflictMessage, 'Tutup']) {
      testWidgets('a failed reload preserves focus on $control', (
        tester,
      ) async {
        final repo = conflictingRepo();
        await _pumpEdit(tester, repo, largeText: true);
        final reload = Completer<void>();
        repo.getScript
          ..gate = reload
          ..queue.add(const ApiFailure.network());
        await _submitEdit(tester);
        tester.view.physicalSize = const Size(1080, 900);
        await tester.pumpAndSettle();

        if (control == 'Tutup') {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        final target = find.text(control);
        expect(Focus.of(tester.element(target)).hasPrimaryFocus, isTrue);
        if (control == 'Tutup') {
          expect(target.hitTestable(), findsOneWidget);
        }

        reload.complete();
        await tester.pumpAndSettle();

        expect(find.text('Coba lagi'), findsOneWidget);
        expect(Focus.of(tester.element(target)).hasPrimaryFocus, isTrue);
        if (control == 'Tutup') {
          expect(target.hitTestable(), findsOneWidget);
        }
      });
    }

    testWidgets('retry restores visible focus to the conflict dismissal', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo, largeText: true);
      repo.getScript.queue.add(const ApiFailure.network());
      await _submitEdit(tester);
      tester.view.physicalSize = const Size(1080, 900);
      await tester.pumpAndSettle();

      final dismiss = find.text('Tutup');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(dismiss)).hasPrimaryFocus, isTrue);

      final retry = find.text('Coba lagi');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(retry)).hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(retry, findsNothing);
      expect(Focus.of(tester.element(dismiss)).hasPrimaryFocus, isTrue);
      expect(dismiss.hitTestable(), findsOneWidget);
    });

    testWidgets('a longer reload error keeps the focused retry visible', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo, largeText: true);
      repo.getScript.queue.addAll([
        const ApiFailure(code: 'UNKNOWN_CODE'),
        const ApiFailure.network(),
      ]);
      await _submitEdit(tester);
      tester.view.physicalSize = const Size(1080, 900);
      await tester.pumpAndSettle();

      final retry = find.text('Coba lagi');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(retry)).hasPrimaryFocus, isTrue);
      expect(retry.hitTestable(), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        ),
        findsOneWidget,
      );
      expect(Focus.of(tester.element(retry)).hasPrimaryFocus, isTrue);
      expect(retry.hitTestable(), findsOneWidget);
    });

    testWidgets('dismissing a failed reload notice focuses the retry action', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo, largeText: true);
      repo.getScript.queue.add(const ApiFailure.network());
      await _submitEdit(tester);
      tester.view.physicalSize = const Size(1080, 900);
      await tester.pumpAndSettle();

      final dismiss = find.text('Tutup');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(dismiss)).hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      final retry = find.text('Coba lagi');
      expect(dismiss, findsNothing);
      expect(Focus.of(tester.element(retry)).hasPrimaryFocus, isTrue);
      expect(retry.hitTestable(), findsOneWidget);
    });

    testWidgets('a failed reload preserves focus on the back button', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo);
      final reload = Completer<void>();
      repo.getScript
        ..gate = reload
        ..queue.add(const ApiFailure.network());
      await _submitEdit(tester);

      final back = Focus.of(tester.element(find.byType(BackButtonIcon)));
      back.requestFocus();
      await tester.pumpAndSettle();
      expect(back.hasPrimaryFocus, isTrue);

      reload.complete();
      await tester.pumpAndSettle();

      expect(find.text(_conflictMessage), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(back.hasPrimaryFocus, isTrue);
    });

    testWidgets('a failed reload leaves keyboard focus in the open dialog', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo);
      final reload = Completer<void>();
      repo.getScript
        ..gate = reload
        ..queue.add(const ApiFailure.network());
      await _submitEdit(tester);

      await tapVisible(tester, find.text('Hapus Kamar'));
      final cancel = Focus.of(tester.element(find.text('Batal')));
      cancel.requestFocus();
      await tester.pumpAndSettle();
      reload.complete();
      await tester.pumpAndSettle();
      expect(cancel.hasPrimaryFocus, isTrue);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text(_conflictMessage), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    for (final largeText in [false, true]) {
      testWidgets('explains a failed room reload at large text: $largeText', (
        tester,
      ) async {
        final repo = conflictingRepo();
        await _pumpEdit(tester, repo, largeText: largeText);
        repo.getScript.queue.add(const ApiFailure.network());

        await _submitEdit(tester);

        expect(find.text(_conflictMessage), findsOneWidget);
        expect(find.text('Coba lagi'), findsOneWidget);
        expect(
          find.text(
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('sudah dimuat ulang'), findsNothing);
        await expectMeetsA11yGuidelines(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a retry confirms success with the conflict still open', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo);
      repo.rooms[0] = _room(version: 5, number: '11');
      await _submitEdit(tester);

      expect(find.text(_conflictMessage), findsOneWidget);
      goTo(tester, '/properti/p1/kamar/r1/ubah');
      await tester.pumpAndSettle();
      expect(labeledTextField(tester, _number).controller!.text, '11');
      await _submitEdit(tester);

      expect(repo.updatedVersions, [3, 5]);
      expect(snackBar('Perubahan tersimpan'), findsOneWidget);
      expect(find.text(_conflictMessage), findsNothing);
    });

    testWidgets('shows the message as plain text without an inline error', (
      tester,
    ) async {
      final repo = conflictingRepo();
      await _pumpEdit(tester, repo);

      await _submitEdit(tester);

      expect(find.byType(RoomFormScreen), findsNothing);
      expect(find.text('Terjadi kesalahan. Coba lagi.'), findsNothing);
    });

    testWidgets('a repeat conflict brings the notice back into view', (
      tester,
    ) async {
      final repo = conflictingRepo()..updateScript.queue.add(_conflict);
      await _pumpEdit(tester, repo, largeText: true);
      await _submitEdit(tester);
      final notice = find.text(_conflictMessage);
      expect(notice.hitTestable(), findsOneWidget);

      await tester.ensureVisible(find.text('Hapus Kamar'));
      await tester.pumpAndSettle();
      expect(notice.hitTestable(), findsNothing);

      goTo(tester, '/properti/p1/kamar/r1/ubah');
      await tester.pumpAndSettle();
      await _submitEdit(tester);

      expect(notice.hitTestable(), findsOneWidget);
      expect(repo.updatedVersions, [3, 3]);
    });

    testWidgets('meets the accessibility guidelines with the banner', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo());

      await _submitEdit(tester);

      expect(find.text(_conflictMessage), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('leaving the room clears the conflict notice', (tester) async {
      await _pumpEdit(tester, conflictingRepo());
      await _submitEdit(tester);
      expect(find.text(_conflictMessage), findsOneWidget);

      goTo(tester, '/keluhan');
      await tester.pumpAndSettle();
      expect(find.text(_conflictMessage), findsNothing);

      goTo(tester, '/properti/p1/kamar/r1');
      await tester.pumpAndSettle();
      expect(find.text(_conflictMessage), findsNothing);
    });

    testWidgets('fits and scales the conflict notice at large text size', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo(), largeText: true);

      await _submitEdit(tester);

      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text(_conflictMessage),
          matching: find.byType(RichText),
        ),
      );
      expect(paragraph.textScaler.scale(14), 28);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the conflict is dismissible in a short window', (
      tester,
    ) async {
      await _pumpEdit(tester, conflictingRepo(), largeText: true);
      await _submitEdit(tester);
      tester.view.physicalSize = const Size(1080, 900);
      await tester.pumpAndSettle();

      final notice = find.text(_conflictMessage);
      expect(Focus.of(tester.element(notice)).hasPrimaryFocus, isTrue);
      final firstLine = tester.getTopLeft(notice) + const Offset(8, 8);
      expect(
        tester.hitTestOnBinding(firstLine).path.map((entry) => entry.target),
        contains(tester.renderObject(notice)),
      );
      final dismiss = find.text('Tutup');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(dismiss.hitTestable(), findsOneWidget);
      expect(Focus.of(tester.element(dismiss)).hasPrimaryFocus, isTrue);
      expect(tester.takeException(), isNull);
      await tester.tap(dismiss);
      await tester.pumpAndSettle();
      expect(find.text(_conflictMessage), findsNothing);
    });
  });

  group('other failures on edit stay on the form', () {
    testWidgets('a field error shows inline and does not close the form', (
      tester,
    ) async {
      final repo = FakeRoomRepository(rooms: [_room()])
        ..updateScript.queue.add(
          const ApiFailure(code: 'VALIDATION_FAILED', field: 'number'),
        );
      await _pumpEdit(tester, repo);

      await _submitEdit(tester);

      expect(labeledFieldError(tester, _number), 'Nomor kamar tidak valid.');
      expect(find.byType(RoomFormScreen), findsOneWidget);
      expect(find.text(_conflictMessage), findsNothing);
    });

    testWidgets(
      'a network failure shows a banner and does not close the form',
      (tester) async {
        final repo = FakeRoomRepository(rooms: [_room()])
          ..updateScript.queue.add(const ApiFailure.network());
        await _pumpEdit(tester, repo);

        await _submitEdit(tester);

        expect(find.text(messageOfCode('NETWORK_ERROR')), findsOneWidget);
        expect(find.byType(RoomFormScreen), findsOneWidget);
        expect(find.text(_conflictMessage), findsNothing);
      },
    );

    testWidgets('a retry after a failure sends the same version', (
      tester,
    ) async {
      final repo = FakeRoomRepository(rooms: [_room(version: 6)])
        ..updateScript.queue.add(const ApiFailure.network());
      await _pumpEdit(tester, repo);
      await _submitEdit(tester);

      await _submitEdit(tester);

      expect(repo.updatedVersions, [6, 6]);
    });
  });
}
