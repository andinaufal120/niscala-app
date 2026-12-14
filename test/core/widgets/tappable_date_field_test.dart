import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/widgets/tappable_date_field.dart';

import '../../helpers/a11y.dart';
import '../../helpers/date_picker_semantics.dart';
import '../../helpers/fields.dart';
import '../../helpers/semantics.dart';

const _label = 'Tanggal diterima (wajib)';
const _icon = Icons.calendar_today_outlined;

Widget _screen(TextEditingController controller, VoidCallback onTap) =>
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: TappableDateField(
            label: 'Tanggal diterima',
            required: true,
            controller: controller,
            onTap: onTap,
          ),
        ),
      ),
    );

void main() {
  testWidgets('shows a calendar cue inside the date field', (tester) async {
    final controller = TextEditingController(text: '13 Des 2026');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_screen(controller, () {}));

    final icon = find.byIcon(_icon);
    expect(icon, findsOneWidget);
    final fieldRect = tester.getRect(fieldLabeled(_label));
    final iconRect = tester.getRect(icon);
    expect(fieldRect.contains(iconRect.center), isTrue);
  });

  testWidgets('keeps the field as the only spoken tap action', (tester) async {
    final controller = TextEditingController(text: '13 Des 2026');
    addTearDown(controller.dispose);
    var taps = 0;
    await tester.pumpWidget(_screen(controller, () => taps++));

    final handle = tester.ensureSemantics();
    try {
      final fieldNodes = tappableNodesAnnouncing(tester, _label);
      expect(fieldNodes, hasLength(1));
      final tapNodes = allSemanticsNodes(tester)
          .where(
            (node) => node.getSemanticsData().hasAction(SemanticsAction.tap),
          )
          .toList();
      expect(tapNodes, hasLength(1));
      expect(announced(tapNodes.single), contains(_label));
      expect(nodesAnnouncing(tester, 'kalender'), isEmpty);

      tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
        fieldNodes.single.id,
        SemanticsAction.tap,
      );
      await tester.pump();
      expect(taps, 1);
    } finally {
      handle.dispose();
    }

    await tester.tap(fieldLabeled(_label));
    await tester.pump();
    expect(taps, 2);
  });

  testWidgets('keeps the calendar cue visible at large text size', (
    tester,
  ) async {
    final controller = TextEditingController(text: '13 Des 2026');
    addTearDown(controller.dispose);
    await pumpAtLargeText(tester, _screen(controller, () {}));

    final icon = find.byIcon(_icon);
    expect(icon, findsOneWidget);
    final fieldRect = tester.getRect(fieldLabeled(_label));
    final iconRect = tester.getRect(icon);
    expect(fieldRect.contains(iconRect.center), isTrue);
    expect(iconRect.top, greaterThanOrEqualTo(0));
    expect(iconRect.bottom, lessThanOrEqualTo(640));
    expect(tester.takeException(), isNull);
  });
}
