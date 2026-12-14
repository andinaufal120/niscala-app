import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/core/session/session_store.dart';
import 'package:niscala/core/widgets/loading_screen.dart';
import 'package:niscala/features/auth/ui/accept_invitation_screen.dart';
import 'package:niscala/features/auth/ui/activation_screen.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/fakes.dart';
import 'auth_ui_helpers.dart';

const _name = 'Nama lengkap (wajib)';
const _email = 'Email (wajib)';
const _password = 'Kata sandi (wajib)';
const _confirm = 'Konfirmasi kata sandi (wajib)';
const _link = 'Tautan undangan (wajib)';

class _GatedSessionStore extends InMemorySessionStore {
  final writeStarted = Completer<void>();
  final finishWrite = Completer<void>();

  @override
  Future<void> write(StoredSession session) async {
    if (!writeStarted.isCompleted) writeStarted.complete();
    await finishWrite.future;
    await super.write(session);
  }
}

Future<InMemorySessionStore> _openRoute(
  WidgetTester tester,
  String path,
  FakeInvitationRepository invitations, {
  FakeAuthRepository? auth,
  FakeGoogleIdentity? google,
  InMemorySessionStore? sessionStore,
}) async {
  useTallScreen(tester);
  final store = sessionStore ?? InMemorySessionStore();
  await tester.pumpWidget(
    buildTestApp(
      store: store,
      auth: auth,
      invitations: invitations,
      google: google,
    ),
  );
  await tester.pumpAndSettle();
  goTo(tester, path);
  await tester.pumpAndSettle();
  return store;
}

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  group('an invitation link arriving on activation', () {
    testWidgets('previews one new token from the open manual activation step', (
      tester,
    ) async {
      final invitations = FakeInvitationRepository();
      await _openRoute(tester, '/aktivasi', invitations);
      await type(tester, _link, 'https://niscala.example/invitations/tok-old');

      goTo(tester, '/invitations/tok-new');
      await tester.pumpAndSettle();

      expect(invitations.previews, ['tok-new']);
      expect(find.byType(ActivationScreen), findsOneWidget);
      expect(textField(tester, _name).controller!.text, 'Budi Santoso');
    });

    testWidgets('loads the new preview and clears drafted credentials', (
      tester,
    ) async {
      final invitations = FakeInvitationRepository();
      await _openRoute(tester, '/aktivasi?token=tok-old', invitations);

      await type(tester, _name, 'Nama Sebelumnya');
      await type(tester, _email, 'sebelumnya@example.com');
      await type(tester, _password, 'rahasia lama');
      await type(tester, _confirm, 'rahasia lama');

      goTo(tester, '/invitations/tok-new');
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/aktivasi');
      expect(invitations.previews, ['tok-old', 'tok-new']);
      expect(textField(tester, _name).controller!.text, 'Budi Santoso');
      expect(textField(tester, _email).controller!.text, isEmpty);
      expect(textField(tester, _password).controller!.text, isEmpty);
      expect(textField(tester, _confirm).controller!.text, isEmpty);
    });

    testWidgets('a newer link supersedes a pending older preview', (
      tester,
    ) async {
      final oldPreviewGate = Completer<void>();
      addTearDown(() {
        if (!oldPreviewGate.isCompleted) oldPreviewGate.complete();
      });
      final invitations = FakeInvitationRepository()
        ..previewGate = oldPreviewGate;

      useTallScreen(tester);
      await tester.pumpWidget(
        buildTestApp(
          store: InMemorySessionStore(),
          invitations: invitations,
        ),
      );
      await tester.pumpAndSettle();
      goTo(tester, '/aktivasi?token=tok-old');
      await tester.pump();

      expect(invitations.previews, ['tok-old']);
      expect(find.byType(ActivationScreen), findsOneWidget);

      invitations
        ..previewGate = null
        ..previewResult = makeInvitationPreview(name: 'Nama Undangan Baru');
      goTo(tester, '/invitations/tok-new');
      await tester.pumpAndSettle();

      expect(invitations.previews, ['tok-old', 'tok-new']);
      expect(textField(tester, _name).controller!.text, 'Nama Undangan Baru');

      invitations.previewResult = makeInvitationPreview(
        name: 'Nama Undangan Lama',
      );
      oldPreviewGate.complete();
      await tester.pumpAndSettle();

      expect(textField(tester, _name).controller!.text, 'Nama Undangan Baru');
      await type(tester, _email, 'baru@example.com');
      await type(tester, _password, 'rahasia baru');
      await type(tester, _confirm, 'rahasia baru');
      await tapAndPump(tester, buttonLabelled('Aktifkan Akun'));

      expect(invitations.activations.map((activation) => activation.token), [
        'tok-new',
      ]);
    });

    testWidgets('a new link cancels redemption after the Google chooser returns', (
      tester,
    ) async {
      final chooserGate = Completer<void>();
      addTearDown(() {
        if (!chooserGate.isCompleted) chooserGate.complete();
      });
      final google = FakeGoogleIdentity()..gate = chooserGate;
      final invitations = FakeInvitationRepository();
      final store = await _openRoute(
        tester,
        '/aktivasi?token=tok-old',
        invitations,
        google: google,
      );

      await tapAndPump(tester, buttonLabelled('Aktifkan dengan Google'));
      expect(google.requests, 1);

      invitations.previewResult = makeInvitationPreview(name: 'Nama Undangan Baru');
      goTo(tester, '/invitations/tok-new');
      await tester.pumpAndSettle();
      expect(textField(tester, _name).controller!.text, 'Nama Undangan Baru');

      chooserGate.complete();
      await tester.pumpAndSettle();

      expect(invitations.googleActivations, isEmpty);
      expect(currentPath(tester), '/aktivasi');
      expect(textField(tester, _name).controller!.text, 'Nama Undangan Baru');
      expect(await store.read(), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a new link stays visible after an earlier password request succeeds', (
      tester,
    ) async {
      final activationGate = Completer<void>();
      addTearDown(() {
        if (!activationGate.isCompleted) activationGate.complete();
      });
      final invitations = FakeInvitationRepository()
        ..activateGate = activationGate;
      final auth = FakeAuthRepository()
        ..loginResult = authSessionFor(UserRole.tenant);
      final store = await _openRoute(
        tester,
        '/aktivasi?token=tok-old',
        invitations,
        auth: auth,
      );

      await type(tester, _name, 'Nama Tautan Lama');
      await type(tester, _email, 'akunlama@example.com');
      await type(tester, _password, 'rahasia lama');
      await type(tester, _confirm, 'rahasia lama');
      await tapAndPump(tester, buttonLabelled('Aktifkan Akun'));

      expect(invitations.activations.single.token, 'tok-old');
      invitations.previewResult = makeInvitationPreview(
        name: 'Nama Undangan Baru',
      );
      goTo(tester, '/invitations/tok-new');
      await tester.pumpAndSettle();
      expect(textField(tester, _name).controller!.text, 'Nama Undangan Baru');

      activationGate.complete();
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/aktivasi');
      expect(textField(tester, _name).controller!.text, 'Nama Undangan Baru');
      expect(await store.read(), isNull);
      expect(tester.takeException(), isNull);

      goTo(tester, '/masuk');
      await tester.pumpAndSettle();
      await type(tester, _email, 'akunlama@example.com');
      await type(tester, _password, 'rahasia lama');
      await tapAndPump(tester, buttonLabelled('Masuk'));
      await tester.pumpAndSettle();

      expect(auth.logins, [
        (email: 'akunlama@example.com', password: 'rahasia lama'),
      ]);
      expect((await store.read())?.role, UserRole.tenant);
    });

    testWidgets('a link arriving during session storage resolves after sign-in', (
      tester,
    ) async {
      final store = _GatedSessionStore();
      addTearDown(() {
        if (!store.finishWrite.isCompleted) store.finishWrite.complete();
      });
      final invitations = FakeInvitationRepository()
        ..activateResult = authSessionFor(UserRole.tenant)
        ..previewAcceptanceResult = makeAcceptancePreview(
          invitation: makeInvitationPreview(role: InvitationRole.tenant),
          accountRole: UserRole.tenant,
        );
      await _openRoute(
        tester,
        '/aktivasi?token=tok-old',
        invitations,
        sessionStore: store,
      );

      await type(tester, _name, 'Nama Tautan Lama');
      await type(tester, _email, 'akunlama@example.com');
      await type(tester, _password, 'rahasia lama');
      await type(tester, _confirm, 'rahasia lama');
      await tapAndPump(tester, buttonLabelled('Aktifkan Akun'));
      await store.writeStarted.future;

      expect(invitations.activations.map((activation) => activation.token), [
        'tok-old',
      ]);
      expect(await store.read(), isNull);

      goTo(tester, '/invitations/tok-new');
      await tester.pump();

      expect(currentPath(tester), '/invitations/tok-new');
      expect(find.byType(LoadingScreen), findsOneWidget);
      expect(find.byType(ActivationScreen), findsNothing);
      expect(invitations.previews, ['tok-old']);
      expect(invitations.acceptancePreviews, isEmpty);

      store.finishWrite.complete();
      await tester.pumpAndSettle();

      expect(currentPath(tester), '/penyewa/akun/undangan');
      expect(find.byType(AcceptInvitationScreen), findsOneWidget);
      expect(find.byType(ActivationScreen), findsNothing);
      expect(invitations.acceptancePreviews, ['tok-new']);
      expect(invitations.activations.map((activation) => activation.token), [
        'tok-old',
      ]);
      expect((await store.read())?.role, UserRole.tenant);
      expect(tester.takeException(), isNull);
    });
  });
}
