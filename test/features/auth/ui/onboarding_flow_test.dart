import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/session/session_controller.dart';
import 'package:niscala/core/widgets/loading_screen.dart';
import 'package:niscala/features/auth/ui/login_screen.dart';
import 'package:niscala/features/auth/ui/register_owner_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';
import '../../../helpers/fakes.dart';
import 'auth_ui_helpers.dart';

const _first = 'Niscala, kelola kost tanpa ribet';
const _second = 'Pembayaran dan keluhan, rapi di satu tempat';
const _third = 'AI ikut membantu pemilik kost';
const _picker = 'Masuk sebagai siapa?';
const _genericLogin = 'Masuk ke Niscala';
const _email = 'Email (wajib)';
const _password = 'Kata sandi (wajib)';

Future<void> _launch(
  WidgetTester tester, {
  String route = '/',
  InMemorySessionStore? store,
  FakeAuthRepository? auth,
  FakeGoogleIdentity? google,
  FakeInvitationRepository? invitations,
}) async {
  await tester.pumpWidget(
    buildTestApp(
      launchRoute: route,
      store: store,
      auth: auth,
      google: google,
      invitations: invitations,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  final label = find.text(text);
  expect(label, findsOneWidget);
  await tester.ensureVisible(label);
  await tester.tap(label);
  await tester.pumpAndSettle();
}

void _expectHeading(WidgetTester tester, Finder heading) {
  final handle = tester.ensureSemantics();
  try {
    expect(tester.getSemantics(heading), isSemantics(isHeader: true));
  } finally {
    handle.dispose();
  }
}

void _expectActiveLogin(WidgetTester tester) {
  final login = find.byType(LoginScreen);
  expect(login, findsOneWidget);
  expect(GoRouterState.of(tester.element(login)).uri.path, '/masuk');
}

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('waits for the session before showing welcome', (tester) async {
    await tester.pumpWidget(
      buildTestApp(launchRoute: '/', store: NeverReadySessionStore()),
    );
    await tester.pump();

    expect(find.byType(LoadingScreen), findsOneWidget);
    expect(find.text(_first), findsNothing);
    expect(find.text(_picker), findsNothing);
  });

  testWidgets(
    'advances and goes back through the three welcome slides by tap',
    (tester) async {
      await _launch(tester);
      expect(currentPath(tester), '/selamat-datang');
      expect(find.text(_first), findsOneWidget);
      expect(find.text('1 dari 3'), findsOneWidget);
      expect(find.text('Kembali'), findsNothing);
      expect(find.text('Masuk'), findsNothing);
      _expectHeading(tester, find.text(_first));
      await expectMeetsA11yGuidelines(tester);

      await tester.pump(const Duration(minutes: 1));
      expect(find.text(_first), findsOneWidget);
      await _tap(tester, 'Lanjut');
      expect(find.text(_second), findsOneWidget);
      expect(find.text('2 dari 3'), findsOneWidget);
      _expectHeading(tester, find.text(_second));
      await expectMeetsA11yGuidelines(tester);

      await _tap(tester, 'Lanjut');
      expect(find.text(_third), findsOneWidget);
      expect(find.text('3 dari 3'), findsOneWidget);
      expect(
        find.text(
          'AI merangkum keluhan dan menandai pembayaran yang berisiko, '
          'sehingga Anda tahu mana yang perlu didahulukan.',
        ),
        findsOneWidget,
      );
      expect(find.text('Lanjut'), findsNothing);
      expect(find.text('Pemilik kost baru? Daftar'), findsOneWidget);
      _expectHeading(tester, find.text(_third));
      await expectMeetsA11yGuidelines(tester);

      await _tap(tester, 'Kembali');
      expect(find.text(_second), findsOneWidget);
      await _tap(tester, 'Kembali');
      expect(find.text(_first), findsOneWidget);
    },
  );

  testWidgets('leaving without completing welcome starts over on relaunch', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, 'Lanjut');
    expect(find.text(_second), findsOneWidget);
    await _closeApp(tester);
    await _launch(tester);

    expect(find.text(_first), findsOneWidget);
    expect(find.text(_second), findsNothing);
  });

  for (final (slide, nextCount, action, destination) in [
    ('first', 0, 'Lewati', '/pilih-peran'),
    ('second', 1, 'Lewati', '/pilih-peran'),
    ('last', 2, 'Lewati', '/pilih-peran'),
    ('last', 2, 'Masuk', '/pilih-peran'),
    ('last', 2, 'Pemilik kost baru? Daftar', '/daftar'),
  ]) {
    testWidgets('$action on the $slide slide completes welcome', (
      tester,
    ) async {
      await _launch(tester);
      for (var i = 0; i < nextCount; i++) {
        await _tap(tester, 'Lanjut');
      }

      await _tap(tester, action);
      expect(currentPath(tester), destination);
      if (destination == '/daftar') {
        expect(find.byType(RegisterOwnerScreen), findsOneWidget);
      } else {
        expect(find.text(_picker), findsOneWidget);
      }

      await _closeApp(tester);
      await _launch(tester);
      expect(currentPath(tester), '/pilih-peran');
      expect(find.text(_picker), findsOneWidget);
      expect(find.text(_first), findsNothing);
    });
  }

  for (final (card, title) in [
    ('Pemilik Kost', RegExp(r'^Masuk sebagai Pemilik( Kost)?$')),
    ('Pengelola Kost', RegExp(r'^Masuk sebagai Pengelola( Kost)?$')),
    ('Penyewa', RegExp(r'^Masuk sebagai Penyewa$')),
  ]) {
    testWidgets('$card opens the existing form with a role heading', (
      tester,
    ) async {
      await _launch(tester);
      await _tap(tester, 'Lewati');
      expect(find.text('Pilih peran Anda di Niscala.'), findsOneWidget);
      expect(find.text('Pemilik Kost'), findsOneWidget);
      expect(find.text('Pengelola Kost'), findsOneWidget);
      expect(find.text('Penyewa'), findsOneWidget);
      _expectHeading(tester, find.text(_picker));
      await expectMeetsA11yGuidelines(tester);

      await _tap(tester, card);
      _expectActiveLogin(tester);
      expect(find.text(_genericLogin), findsNothing);
      _expectHeading(tester, find.textContaining(title));
      expectCredentialField(tester, _email, AutofillHints.email);
      expectCredentialField(tester, _password, AutofillHints.password);
      expect(find.text('Masuk dengan Google'), findsOneWidget);
      expect(find.text('Aktifkan dengan tautan undangan'), findsOneWidget);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets(
    'direct sign-in keeps the generic heading and is not completion',
    (tester) async {
      await _launch(tester, route: '/masuk');
      expect(currentPath(tester), '/masuk');
      expect(find.text(_genericLogin), findsOneWidget);
      expect(find.text(_first), findsNothing);

      await _closeApp(tester);
      await _launch(tester);
      expect(find.text(_first), findsOneWidget);
    },
  );

  testWidgets('Android Back lets the user choose another role', (tester) async {
    await _launch(tester);
    await _tap(tester, 'Lewati');
    await _tap(tester, 'Penyewa');
    expect(find.text('Masuk sebagai Penyewa'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(currentPath(tester), '/pilih-peran');
    expect(find.text(_picker), findsOneWidget);

    await _tap(tester, 'Pemilik Kost');
    _expectActiveLogin(tester);
    expect(
      find.textContaining(RegExp(r'^Masuk sebagai Pemilik')),
      findsOneWidget,
    );
    expect(find.text('Masuk sebagai Penyewa'), findsNothing);
  });

  testWidgets('email sign-in follows the account role returned by the server', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..loginResult = authSessionFor(UserRole.tenant);
    await _launch(tester, auth: auth);
    await _tap(tester, 'Lewati');
    await _tap(tester, 'Pemilik Kost');
    await type(tester, _email, 'budi@example.com');
    await type(tester, _password, 'rahasia panjang');
    await _tap(tester, 'Masuk');

    expect(auth.logins, [
      (email: 'budi@example.com', password: 'rahasia panjang'),
    ]);
    expect(currentPath(tester), '/penyewa/beranda');
  });

  testWidgets('Google sign-in still opens the backend-assigned Admin home', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..googleLoginResult = authSessionFor(UserRole.admin);
    final google = FakeGoogleIdentity();
    await _launch(tester, auth: auth, google: google);
    await _tap(tester, 'Lewati');
    await _tap(tester, 'Penyewa');
    await _tap(tester, 'Masuk dengan Google');

    expect(google.requests, 1);
    expect(auth.googleLogins, ['google-token-1']);
    expect(currentPath(tester), '/admin');
  });

  testWidgets('an error keeps the selected heading and accessible sign-in', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..loginFailure = const ApiFailure(code: 'INVALID_CREDENTIALS');
    await _launch(tester, auth: auth);
    await _tap(tester, 'Lewati');
    await _tap(tester, 'Penyewa');
    await type(tester, _email, 'budi@example.com');
    await type(tester, _password, 'rahasia panjang');
    await _tap(tester, 'Masuk');

    _expectActiveLogin(tester);
    expect(find.text('Masuk sebagai Penyewa'), findsOneWidget);
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    await expectMeetsA11yGuidelines(tester);
  });

  for (final (transition, deleted) in [
    ('an expired session', false),
    ('account deletion', true),
  ]) {
    testWidgets('$transition opens generic sign-in even before welcome', (
      tester,
    ) async {
      final store = InMemorySessionStore(storedSession(role: UserRole.admin));
      await _launch(tester, store: store);
      expect(currentPath(tester), '/admin');
      final controller = containerOf(tester)
          .read(sessionControllerProvider.notifier);
      if (deleted) {
        await controller.endAfterAccountDeletion();
      } else {
        controller.expire();
      }
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/masuk');
      expect(find.text(_genericLogin), findsOneWidget);
      expect(
        find.text('Akun Anda sudah dihapus.'),
        deleted ? findsOneWidget : findsNothing,
      );
      expect(find.text(_first), findsNothing);
    });
  }

  for (final (link, destination) in [
    ('/invitations/tok-1', '/aktivasi'),
    ('/password-reset?token=tok-1', '/atur-ulang-kata-sandi'),
    ('/email-change?token=tok-1', '/konfirmasi-email-baru'),
  ]) {
    testWidgets('an initial $link takes precedence over first welcome', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      final invitations = FakeInvitationRepository();
      await _launch(tester, route: link, auth: auth, invitations: invitations);

      expect(currentPath(tester), destination);
      expect(find.text(_first), findsNothing);
      expect(find.text(_picker), findsNothing);
      expect(
        [
          ...invitations.previews,
          ...auth.passwordResetPreviews,
          ...auth.emailChangeConfirmations,
        ],
        ['tok-1'],
      );

      await _closeApp(tester);
      await _launch(tester);
      expect(find.text(_first), findsOneWidget);
    });
  }

  testWidgets('all new screens and actions fit at 200 percent text size', (
    tester,
  ) async {
    await pumpAtLargeText(tester, buildTestApp(launchRoute: '/'));
    await tester.pumpAndSettle();
    expect(find.text(_first), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _tap(tester, 'Lanjut');
    expect(find.text(_second), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _tap(tester, 'Lanjut');
    expect(find.text(_third), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tap(tester, 'Masuk');
    expect(find.text(_picker), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _tap(tester, 'Pengelola Kost');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
