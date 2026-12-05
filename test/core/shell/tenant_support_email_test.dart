import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala_api/api.dart';

import '../../features/account/ui/account_ui_helpers.dart';
import '../../features/rent_bills/ui/rent_bill_ui_helpers.dart'
    show captureClipboard;
import '../../helpers/a11y.dart';
import '../../helpers/fakes.dart';

const _helpLabel = 'Bantuan';
const _address = 'hello@niscala.andinaufal.com';
const _copyLabel = 'Salin alamat email';

Future<void> _openTenantAccount(
  WidgetTester tester,
  FakeExternalLinkOpener links, {
  bool largeText = false,
}) => pumpAccountApp(
  tester,
  FakeAccountRepository(),
  role: UserRole.tenant,
  externalLinks: links,
  largeText: largeText,
);

void main() {
  testWidgets('Bantuan opens a draft to the support email address', (
    tester,
  ) async {
    final links = FakeExternalLinkOpener();
    await _openTenantAccount(tester, links);

    final help = find.text(_helpLabel);
    expect(help, findsOneWidget);
    await tester.ensureVisible(help);
    final handle = tester.ensureSemantics();
    try {
      expect(
        tester.getSemantics(help),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(tester.getSemantics(help).label, startsWith(_helpLabel));
    } finally {
      handle.dispose();
    }
    await expectMeetsA11yGuidelines(tester);
    expect(links.opened, isEmpty);

    await tapVisible(tester, help);

    expect(links.opened, [Uri(scheme: 'mailto', path: _address)]);
    expect(currentPath(tester), accountPath(UserRole.tenant));
  });

  for (final role in [UserRole.owner, UserRole.manager]) {
    testWidgets('the tenant support action is absent for a $role', (
      tester,
    ) async {
      await pumpAccountApp(tester, FakeAccountRepository(), role: role);

      expect(find.text(_helpLabel), findsNothing);
    });
  }

  for (final openerThrows in [false, true]) {
    testWidgets('offers the copyable address when opening email '
        '${openerThrows ? 'throws' : 'is unavailable'}', (tester) async {
      final links = FakeExternalLinkOpener()..result = false;
      if (openerThrows) {
        links.failure = PlatformException(code: 'unavailable');
      }
      final copied = captureClipboard(tester);
      await _openTenantAccount(tester, links, largeText: true);

      await tapVisible(tester, find.text(_helpLabel));

      expect(links.opened, [Uri(scheme: 'mailto', path: _address)]);
      expect(find.text(_address).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectMeetsA11yGuidelines(tester);

      await tapVisible(tester, find.text(_copyLabel));

      expect(copied, [_address]);
      expect(currentPath(tester), accountPath(UserRole.tenant));
    });
  }
}
