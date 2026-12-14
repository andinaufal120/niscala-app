import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/session/session_controller.dart';
import 'package:niscala_api/api.dart';

import '../features/auth/ui/auth_ui_helpers.dart';
import '../helpers/fakes.dart';

const _unknownRoutes = <(UserRole, String, String)>[
  (UserRole.owner, '/properti/p1/_unknown', '/beranda'),
  (UserRole.manager, '/properti/p1/_unknown', '/beranda'),
  (UserRole.tenant, '/penyewa/keluhan/c1/_unknown', '/penyewa/beranda'),
  (UserRole.admin, '/admin/u1/_unknown', '/admin'),
];

Future<void> _openUnknownRoute(
  WidgetTester tester,
  String route, {
  StoredSession? session,
}) async {
  useTallScreen(tester);
  await tester.pumpWidget(buildTestApp(store: InMemorySessionStore(session)));
  await tester.pumpAndSettle();
  goTo(tester, route);
  await tester.pumpAndSettle();
}

void main() {
  group('unknown nested routes', () {
    for (final (role, route, home) in _unknownRoutes) {
      testWidgets('returns a verified $role to its home', (tester) async {
        await _openUnknownRoute(
          tester,
          route,
          session: storedSession(role: role),
        );

        expect(currentPath(tester), home);
      });
    }

    testWidgets('returns a signed-out user to login', (tester) async {
      await _openUnknownRoute(tester, '/admin/u1/_unknown');

      expect(currentPath(tester), '/masuk');
    });

    testWidgets('returns a user with unverified email to verification', (
      tester,
    ) async {
      await _openUnknownRoute(
        tester,
        '/admin/u1/_unknown',
        session: storedSession(emailVerified: false),
      );

      expect(currentPath(tester), '/verifikasi-email');
    });
  });
}
