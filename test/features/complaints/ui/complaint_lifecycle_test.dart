import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/widgets/action_footer.dart';
import 'package:niscala/features/complaints/ui/tenant_complaint_detail_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/fakes.dart';
import 'complaint_ui_helpers.dart';

const _edit = 'Ubah Keluhan';
const _withdraw = 'Tarik Keluhan';
const _reason = 'Keran sudah diganti oleh teknisi.';

FakeComplaintRepository _repo(Complaint complaint) =>
    FakeComplaintRepository(complaints: [complaint]);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: anyButton());

Future<void> _openTenant(WidgetTester tester, FakeComplaintRepository repo) =>
    pumpComplaintApp(
      tester,
      repo,
      role: UserRole.tenant,
      path: '/penyewa/keluhan/c1',
    );

Complaint _withInitialHistory({
  ComplaintStatus status = ComplaintStatus.new_,
  DateTime? withdrawnAt,
  ComplaintUrgency? tenantUrgency,
}) => makeComplaint(
  status: status,
  withdrawnAt: withdrawnAt,
  tenantUrgency: tenantUrgency,
  hasPhoto: true,
  statusChanges: [
    statusChange(ComplaintStatus.new_, DateTime.utc(2026, 10, 18, 12)),
  ],
);

void main() {
  group('tenant correction and withdrawal actions', () {
    testWidgets(
      'shows correction and withdrawal only while the complaint is new',
      (tester) async {
        for (final complaint in [
          _withInitialHistory(),
          _withInitialHistory(status: ComplaintStatus.inProgress),
          _withInitialHistory(status: ComplaintStatus.done),
          _withInitialHistory(
            status: ComplaintStatus.done,
            withdrawnAt: DateTime.utc(2026, 10, 20),
          ),
        ]) {
          final repo = _repo(complaint);
          await _openTenant(tester, repo);

          if (complaint.status == ComplaintStatus.new_) {
            expect(_button(_edit), findsOneWidget);
            expect(_button(_withdraw), findsOneWidget);
          } else {
            expect(find.text(_edit), findsNothing);
            expect(find.text(_withdraw), findsNothing);
          }

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        }
      },
    );

    testWidgets('management does not receive tenant correction actions', (
      tester,
    ) async {
      final repo = _repo(_withInitialHistory());
      await pumpComplaintApp(
        tester,
        repo,
        role: UserRole.owner,
        path: '/keluhan/c1',
      );

      expect(find.text(_edit), findsNothing);
      expect(find.text(_withdraw), findsNothing);
    });

    testWidgets('edits the text and preserves the original photo and history', (
      tester,
    ) async {
      final complaint = _withInitialHistory(
        tenantUrgency: ComplaintUrgency.high,
      );
      final repo = _repo(complaint);
      await _openTenant(tester, repo);

      await tapVisible(tester, _button(_edit));
      final input = find.byType(TextField).first;
      expect(
        tester.widget<TextField>(input).controller!.text,
        complaint.description,
      );
      await tester.enterText(
        input,
        'Keran kamar mandi sudah bocor cukup deras.',
      );
      await tester.pump();

      final footer = find.byType(ActionFooter);
      final save = find.descendant(
        of: footer,
        matching: find.byType(FilledButton),
      );
      await tapVisible(tester, save);

      expect(repo.edited, hasLength(1));
      expect(repo.edited.single.id, 'c1');
      expect(
        repo.edited.single.input.description,
        'Keran kamar mandi sudah bocor cukup deras.',
      );
      expect(repo.edited.single.input.tenantUrgency, isNull);
      expect(repo.complaints.single.createdAt, complaint.createdAt);
      expect(repo.complaints.single.room.id, complaint.room.id);
      expect(repo.complaints.single.hasPhoto, isTrue);
      expect(repo.complaints.single.statusChanges, complaint.statusChanges);
      expect(repo.complaints.single.editedAt, isNotNull);
    });

    testWidgets('saving a correction locks its inputs until detail refreshes', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repo = _repo(
        _withInitialHistory(tenantUrgency: ComplaintUrgency.high),
      )..editScript.gate = gate;
      await _openTenant(tester, repo);
      await tapVisible(tester, _button(_edit));

      const savedDescription = 'Keran kamar mandi sudah diperbaiki teknisi.';
      final description = find.byType(TextField).first;
      final urgency = find.byType(DropdownButton<ComplaintUrgency?>);
      await tester.enterText(description, savedDescription);
      await tester.tap(find.text('Simpan'));
      await tester.pump();

      try {
        expect(repo.edited, hasLength(1));
        final field = tester.widget<TextField>(description);
        expect(field.enabled == false || field.readOnly, isTrue);
        expect(field.controller!.text, savedDescription);
        expect(
          tester.widget<DropdownButton<ComplaintUrgency?>>(urgency).onChanged,
          isNull,
        );

        await tester.tap(urgency, warnIfMissed: false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Rendah').hitTestable(), findsNothing);
        expect(repo.edited, hasLength(1));
      } finally {
        gate.complete();
      }
      await tester.pumpAndSettle();

      expect(find.byType(TenantComplaintDetailScreen), findsOneWidget);
      expect(find.text('Simpan'), findsNothing);
      expect(find.text(savedDescription), findsOneWidget);
      expect(repo.complaints.single.tenantUrgency, ComplaintUrgency.high);
    });

    testWidgets('a delayed edit refreshes the detail and list after leaving edit', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repo = _repo(_withInitialHistory())..editScript.gate = gate;
      await pumpComplaintApp(
        tester,
        repo,
        role: UserRole.tenant,
        path: '/penyewa/keluhan',
      );
      await tapVisible(tester, find.text(_withInitialHistory().description));
      await tester.pumpAndSettle();
      await tapVisible(tester, _button(_edit));
      await tester.enterText(
        find.byType(TextField).first,
        'Keran kamar mandi sudah diperbaiki teknisi.',
      );
      final save = find.descendant(
        of: find.byType(ActionFooter),
        matching: find.byType(FilledButton),
      );
      await tester.tap(save);
      await tester.pump();
      expect(repo.edited, hasLength(1));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TenantComplaintDetailScreen), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Keran kamar mandi sudah diperbaiki teknisi.'), findsOneWidget);

      goTo(tester, '/penyewa/keluhan');
      await tester.pumpAndSettle();
      expect(find.text('Keran kamar mandi sudah diperbaiki teknisi.'), findsOneWidget);
    });

    testWidgets('urgency-only edit omits the unchanged description', (
      tester,
    ) async {
      final repo = _repo(
        _withInitialHistory(tenantUrgency: ComplaintUrgency.low),
      );
      await _openTenant(tester, repo);
      await tapVisible(tester, _button(_edit));

      final dropdown = find.byWidgetPredicate(
        (widget) => widget is DropdownButton<ComplaintUrgency?>,
      );
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tinggi').last);
      await tester.pumpAndSettle();
      final save = find.descendant(
        of: find.byType(ActionFooter),
        matching: find.byType(FilledButton),
      );
      await tapVisible(tester, save);

      expect(repo.edited, hasLength(1));
      expect(repo.edited.single.input.description, isNull);
      expect(repo.edited.single.input.tenantUrgency, ComplaintUrgency.high);
    });

    testWidgets('urgency edit label is included in the dropdown semantics', (
      tester,
    ) async {
      final repo = _repo(
        _withInitialHistory(tenantUrgency: ComplaintUrgency.low),
      );
      await _openTenant(tester, repo);
      await tapVisible(tester, _button(_edit));

      final handle = tester.ensureSemantics();
      try {
        final dropdown = find.byWidgetPredicate(
          (widget) => widget is DropdownButton<ComplaintUrgency?>,
        );
        final data = tester.getSemantics(dropdown).getSemanticsData();
        expect(data.label, contains('Urgensi menurut Anda (opsional)'));
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('a delayed withdrawal refreshes the list after leaving detail', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repo = _repo(_withInitialHistory())..withdrawScript.gate = gate;
      await pumpComplaintApp(
        tester,
        repo,
        role: UserRole.tenant,
        path: '/penyewa/keluhan',
      );
      await tapVisible(tester, find.text(_withInitialHistory().description));
      await tester.pumpAndSettle();
      await tapVisible(tester, _button(_withdraw));
      final confirm = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      );
      await tester.tap(confirm);
      await tester.pump();
      expect(repo.withdrawn, ['c1']);

      goTo(tester, '/penyewa/keluhan');
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Ditarik'), findsOneWidget);
      expect(find.text('Baru'), findsNothing);
    });

    testWidgets('asks before withdrawing and leaves the complaint on cancel', (
      tester,
    ) async {
      final repo = _repo(_withInitialHistory());
      await _openTenant(tester, repo);

      await tapVisible(tester, _button(_withdraw));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(repo.withdrawn, isEmpty);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(repo.withdrawn, isEmpty);
      expect(find.byType(TenantComplaintDetailScreen), findsOneWidget);
    });

    testWidgets('withdrawal records a terminal outcome and retains history', (
      tester,
    ) async {
      final repo = _repo(_withInitialHistory());
      await _openTenant(tester, repo);

      await tapVisible(tester, _button(_withdraw));
      final dialogActions = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      );
      await tester.tap(dialogActions.last);
      await tester.pumpAndSettle();

      expect(repo.withdrawn, ['c1']);
      expect(repo.complaints.single.status, ComplaintStatus.done);
      expect(repo.complaints.single.withdrawnAt, isNotNull);
      expect(
        repo.complaints.single.statusChanges.last.event,
        ComplaintHistoryEvent.withdrawn,
      );
      expect(repo.complaints.single.statusChanges, hasLength(2));
      expect(repo.complaints.single.hasPhoto, isTrue);
      expect(find.text(_edit), findsNothing);
      expect(find.text(_withdraw), findsNothing);
    });

    testWidgets('a withdrawn complaint leaves Aktif and remains in Selesai', (
      tester,
    ) async {
      final withdrawnAt = DateTime.utc(2026, 10, 20, 8, 30);
      final repo = _repo(
        makeComplaint(
          status: ComplaintStatus.done,
          withdrawnAt: withdrawnAt,
          statusChanges: [
            statusChange(ComplaintStatus.new_, DateTime.utc(2026, 10, 18, 12)),
            statusChange(
              ComplaintStatus.done,
              withdrawnAt,
              event: ComplaintHistoryEvent.withdrawn,
            ),
          ],
        ),
      );
      await pumpComplaintApp(
        tester,
        repo,
        role: UserRole.tenant,
        path: '/penyewa/keluhan',
      );

      expect(find.textContaining('Keran air di kamar mandi'), findsNothing);
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Keran air di kamar mandi'), findsOneWidget);
      expect(find.text('Ditarik'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
    });

    testWidgets('shows tenant urgency separately from management triage', (
      tester,
    ) async {
      final complaint = makeComplaint(
        tenantUrgency: ComplaintUrgency.high,
        classification: makeComplaintClassification(
          urgency: ComplaintUrgency.low,
        ),
      );
      await _openTenant(tester, _repo(complaint));

      expect(
        find.textContaining('Tinggi'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Rendah'),
        findsOneWidget,
      );
    });
  });

  group('management complaint transitions', () {
    testWidgets('management keeps triage order when tenant reports differ', (
      tester,
    ) async {
      final repo = FakeComplaintRepository(
        complaints: [
          makeComplaint(
            id: 'triage-high',
            description: 'Lampu ruang utama mati dan berasap.',
            tenantUrgency: ComplaintUrgency.low,
            classification: makeComplaintClassification(
              urgency: ComplaintUrgency.high,
            ),
          ),
          makeComplaint(
            id: 'tenant-high',
            description: 'Keran dapur menetes pelan sepanjang hari.',
            tenantUrgency: ComplaintUrgency.high,
            classification: makeComplaintClassification(
              urgency: ComplaintUrgency.low,
            ),
          ),
        ],
      );
      await pumpComplaintApp(
        tester,
        repo,
        role: UserRole.owner,
        path: '/keluhan',
      );

      expect(
        tester.getTopLeft(find.text('Lampu ruang utama mati dan berasap.')).dy,
        lessThan(
          tester
              .getTopLeft(
                find.text('Keran dapur menetes pelan sepanjang hari.'),
              )
              .dy,
        ),
      );
      expect(find.text('Tinggi'), findsOneWidget);
      expect(find.text('Rendah'), findsOneWidget);
    });

    testWidgets(
      'direct resolution and reopening require reasons and retain the path',
      (tester) async {
        final repo = _repo(_withInitialHistory());
        await pumpComplaintApp(
          tester,
          repo,
          role: UserRole.owner,
          path: '/keluhan/c1',
        );

        for (final step in [
          (
            label: 'Selesaikan Keluhan',
            status: ComplaintStatus.done,
            reasonRequired: true,
          ),
          (
            label: 'Buka Kembali',
            status: ComplaintStatus.inProgress,
            reasonRequired: true,
          ),
          (
            label: 'Selesaikan Keluhan',
            status: ComplaintStatus.done,
            reasonRequired: false,
          ),
        ]) {
          await tapVisible(tester, _button(step.label));
          expect(find.byType(BottomSheet), findsOneWidget);
          final field = find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          );
          final confirm = find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(FilledButton),
          );

          if (step.reasonRequired) {
            await tester.tap(confirm);
            await tester.pumpAndSettle();
            expect(
              repo.statusChanged,
              hasLength(repo.complaints.single.statusChanges.length - 1),
            );
            expect(find.byType(BottomSheet), findsOneWidget);

            await tester.enterText(field, _reason);
            await tester.pump();
          }
          await tester.tap(confirm);
          await tester.pumpAndSettle();
          expect(repo.statusChanged.last.status, step.status);
          expect(
            repo.statusChanged.last.handlingNote,
            step.reasonRequired ? _reason : isNull,
          );
        }

        expect(
          repo.complaints.single.statusChanges.map((change) => change.status),
          [
            ComplaintStatus.new_,
            ComplaintStatus.done,
            ComplaintStatus.inProgress,
            ComplaintStatus.done,
          ],
        );
        expect(
          repo.complaints.single.statusChanges
              .skip(1)
              .map((change) => change.handlingNote),
          [_reason, _reason, null],
        );
        expect(find.text('management-user'), findsNothing);
      },
    );
  });
}
