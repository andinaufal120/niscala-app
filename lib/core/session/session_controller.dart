import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/api_failure_mapper.dart';
import 'package:niscala/core/api/auth_http_client.dart';
import 'package:niscala/core/api/http_providers.dart';
import 'package:niscala/core/session/secure_session_store.dart';
import 'package:niscala/core/session/session_store.dart';
import 'package:niscala_api/api.dart';

export 'package:niscala/core/session/session_store.dart' show StoredSession;

sealed class SessionState {
  const SessionState();
}

/// The stored session has not been read yet.
class SessionLoading extends SessionState {
  const SessionLoading();
}

class SignedOut extends SessionState {
  const SignedOut({this.accountDeleted = false});

  /// Whether the session ended because the account was deleted, so the sign in
  /// screen can say so.
  final bool accountDeleted;
}

class SignedIn extends SessionState {
  const SignedIn({required this.role, required this.emailVerified});

  final UserRole role;
  final bool emailVerified;
}

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => const SecureSessionStore(),
);

/// Exchanges a refresh token for a new token pair. It uses a client without
/// authentication, so a failing refresh cannot trigger another refresh.
final refreshTokensProvider = Provider<Future<AuthTokens> Function(String)>((
  ref,
) {
  final api = AuthApi(
    ApiClient(basePath: ref.watch(apiBaseUrlProvider))
      ..client = ref.watch(httpClientProvider),
  );
  return (refreshToken) async {
    try {
      final tokens = await api.refreshTokens(
        RefreshInput(refreshToken: refreshToken),
      );
      return tokens!;
    } on Object catch (error) {
      throw toApiFailure(error);
    }
  };
});

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Rises on every sign-in. Providers that hold one user's data are rebuilt when
/// it rises, so the next user starts with an empty cache. Nothing is rebuilt on
/// sign-out, so no request is sent while signed out.
final sessionGenerationProvider = NotifierProvider<SessionGeneration, int>(
  SessionGeneration.new,
);

class SessionGeneration extends Notifier<int> {
  @override
  int build() => 0;

  void advance() => state++;
}

/// The role of the signed-in user, or null when no one is signed in.
final currentRoleProvider = Provider<UserRole?>((ref) {
  return switch (ref.watch(sessionControllerProvider)) {
    SignedIn(:final role) => role,
    _ => null,
  };
});

class SessionController extends Notifier<SessionState> implements TokenSource {
  StoredSession? _session;
  Future<bool>? _refreshing;

  @override
  SessionState build() => const SessionLoading();

  SessionStore get _store => ref.read(sessionStoreProvider);

  @override
  String? get accessToken => _session?.accessToken;

  Future<void> restore() async {
    _session = await _store.read();
    state = _stateFor(_session);
  }

  Future<void> signIn(AuthSession session, {bool activation = false}) async {
    final stored = StoredSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      role: session.account.role,
      emailVerified: session.account.emailVerified,
    );
    final previousState = state;
    if (activation) state = const SessionLoading();
    try {
      await _store.write(stored);
    } on Object {
      if (activation) state = previousState;
      rethrow;
    }
    _session = stored;
    // Raised before the state is published, so a listener of SignedIn already
    // sees the new generation and the new access token.
    ref.read(sessionGenerationProvider.notifier).advance();
    state = _stateFor(stored);
  }

  Future<void> markEmailVerified() async {
    final stored = _session?.copyWith(emailVerified: true);
    if (stored == null) return;
    await _store.write(stored);
    _session = stored;
    state = _stateFor(stored);
  }

  Future<void> signOut() => _endSession(const SignedOut());

  /// Ends the session after the account was deleted. It clears the local
  /// session only and makes no logout request.
  Future<void> endAfterAccountDeletion() =>
      _endSession(const SignedOut(accountDeleted: true));

  Future<void> _endSession(SignedOut ended) async {
    _session = null;
    state = ended;
    await _store.clear();
  }

  @override
  void expire() => unawaited(signOut());

  /// Gets a new token pair. Concurrent calls share one request. Any failure
  /// ends the session.
  @override
  Future<bool> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final current = _session;
    if (current == null) return false;
    try {
      final tokens = await ref.read(refreshTokensProvider)(
        current.refreshToken,
      );
      final stored = current.copyWith(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      await _store.write(stored);
      _session = stored;
      return true;
    } on Object {
      await signOut();
      return false;
    }
  }

  SessionState _stateFor(StoredSession? session) => session == null
      ? const SignedOut()
      : SignedIn(role: session.role, emailVerified: session.emailVerified);
}
