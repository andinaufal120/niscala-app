import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/core/theme.dart';
import 'package:niscala/features/auth/data/invitation_repository.dart';
import 'package:niscala/features/auth/invitation_scanner.dart';
import 'package:niscala/features/auth/ui/accept_invitation_screen.dart';
import 'package:niscala/features/auth/ui/activation_screen.dart';

import '../../../helpers/fakes.dart';
import 'auth_ui_helpers.dart';

const _scan = 'Pindai kode QR';
const _paste = 'Tempel tautan';
const _link = 'Tautan undangan (wajib)';

Future<void> _show(
  WidgetTester tester, {
  required bool signedIn,
  required FakeInvitationRepository invitations,
  required Future<String?> Function(BuildContext) scan,
  Set<String> hosts = const {'api.example.test', 'legacy.example.test'},
}) async {
  useTallScreen(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        invitationRepositoryProvider.overrideWithValue(invitations),
        invitationScannerProvider.overrideWithValue(scan),
        invitationScanHostsProvider.overrideWithValue(hosts),
      ],
      child: MaterialApp.router(
        theme: buildTheme(),
        routerConfig: GoRouter(routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => signedIn
                ? const AcceptInvitationScreen()
                : const ActivationScreen(),
          ),
        ]),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('id'));
  for (final signedIn in [false, true]) {
    group(signedIn ? 'signed-in invitation' : 'activation invitation', () {
      testWidgets('shows scan and paste and opens neither until requested', (tester) async {
        var scans = 0;
        var reads = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.getData') reads++;
              return null;
            });
        addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null));
        await _show(tester, signedIn: signedIn, invitations: FakeInvitationRepository(),
          scan: (_) async { scans++; return null; });
        expect(buttonLabelled(_scan), findsOneWidget);
        expect(buttonLabelled(_paste), findsOneWidget);
        expect(scans, 0);
        expect(reads, 0);
        await tester.tap(buttonLabelled(_scan));
        await tester.pumpAndSettle();
        expect(scans, 1);
        expect(reads, 0);
        expect(field(_link), findsOneWidget);
      });

      for (final raw in [
        'https://api.example.test/invitations/tok-1',
        'https://legacy.example.test/invitations/tok-1',
      ]) {
        testWidgets('a supported scan previews $raw', (tester) async {
          final invitations = FakeInvitationRepository();
          await _show(tester, signedIn: signedIn, invitations: invitations, scan: (_) async => raw);
          await tester.tap(buttonLabelled(_scan));
          await tester.pumpAndSettle();
          expect(signedIn ? invitations.acceptancePreviews : invitations.previews, ['tok-1']);
          if (signedIn) {
            expect(buttonLabelled('Terima undangan'), findsOneWidget);
          } else {
            expect(field('Nama lengkap (wajib)'), findsOneWidget);
          }
        });
      }

      for (final raw in [
        'http://api.example.test/invitations/tok-1',
        'https://evil.example.test/invitations/tok-1',
        'https://api.example.test.evil.test/invitations/tok-1',
        'https://api.example.test/invitations/',
        'https://api.example.test/invitations/tok-1/extra',
        'https://api.example.test/other/tok-1',
        'tok-1',
        'not a url',
      ]) {
        testWidgets('rejects unsupported scan $raw and preserves manual entry', (tester) async {
          final invitations = FakeInvitationRepository();
          await _show(tester, signedIn: signedIn, invitations: invitations, scan: (_) async => raw);
          await tester.tap(buttonLabelled(_scan));
          await tester.pumpAndSettle();
          expect(invitations.previews, isEmpty);
          expect(invitations.acceptancePreviews, isEmpty);
          expect(field(_link), findsOneWidget);
          expect(buttonLabelled(_paste), findsOneWidget);
        });
      }

      testWidgets('camera denial leaves manual entry usable', (tester) async {
        final invitations = FakeInvitationRepository();
        await _show(tester, signedIn: signedIn, invitations: invitations,
          scan: (_) async => throw PlatformException(code: 'camera_denied'));
        await tester.tap(buttonLabelled(_scan));
        await tester.pumpAndSettle();
        expect(field(_link), findsOneWidget);
        expect(invitations.previews, isEmpty);
        expect(invitations.acceptancePreviews, isEmpty);
        await type(tester, _link, 'legacy-token');
        await tester.tap(buttonLabelled('Lanjut'));
        await tester.pumpAndSettle();
        expect(signedIn ? invitations.acceptancePreviews : invitations.previews, ['legacy-token']);
      });

      testWidgets('paste reads clipboard only after explicit action', (tester) async {
        var reads = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.getData') {
                reads++;
                return {'text': 'https://old-host.example/invitations/pasted-token'};
              }
              return null;
            });
        addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null));
        final invitations = FakeInvitationRepository();
        await _show(tester, signedIn: signedIn, invitations: invitations, scan: (_) async => null);
        expect(reads, 0);
        await tester.tap(buttonLabelled(_paste));
        await tester.pumpAndSettle();
        expect(reads, 1);
        await tester.tap(buttonLabelled('Lanjut'));
        await tester.pumpAndSettle();
        expect(signedIn ? invitations.acceptancePreviews : invitations.previews, ['pasted-token']);
      });
    });
  }
}
