import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/fakes.dart';
import 'management_payment_ui_helpers.dart';

void main() {
  setUpAll(initializeIndonesianDates);

  for (final role in [UserRole.owner, UserRole.manager]) {
    testWidgets(
      'property picker scrolls to the last property at 200% for $role',
      (tester) async {
        final properties = FakePropertyRepository(
          properties: [
            for (var i = 1; i <= 20; i++)
              makeProperty(id: 'p$i', name: 'Properti $i'),
          ],
        );
        final management = FakeManagementRentBillRepository(
          items: {for (var i = 1; i <= 20; i++) 'p$i': []},
        );
        await pumpManagementPayments(
          tester,
          role: role,
          properties: properties,
          management: management,
          largeText: true,
        );
        expect(management.listed.single.propertyId, isNull);
        await tester.tap(find.text(allPaymentProperties));
        await tester.pumpAndSettle();
        expect(find.text('Pilih properti'), findsOneWidget);
        expect(tester.takeException(), isNull);

        final sheet = find.byType(BottomSheet);
        final list = find
            .descendant(of: sheet, matching: find.byType(Scrollable))
            .first;
        final last = find.text('Properti 20');
        await tester.scrollUntilVisible(last, 200, scrollable: list);
        await tester.pumpAndSettle();
        final handle = tester.ensureSemantics();
        final node = tester.getSemantics(last);
        expect(node.label, contains('Properti 20'));
        expect(node, isSemantics(isButton: true, hasTapAction: true));
        expect(node.rect.height, greaterThanOrEqualTo(48));
        expect(node.rect.width, greaterThanOrEqualTo(48));
        handle.dispose();
        await tester.tap(last);
        await tester.pumpAndSettle();

        expect(management.listed.map((call) => call.propertyId), [null, 'p20']);
        expect(management.overviewCalls, 0);
        expect(find.text('Properti 20'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
