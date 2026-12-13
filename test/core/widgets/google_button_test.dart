import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/theme.dart';
import 'package:niscala/core/widgets/google_button.dart';

import '../../helpers/a11y.dart';

Widget _app({
  required String label,
  required VoidCallback? onPressed,
  double? width,
}) => MaterialApp(
  theme: buildTheme(),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        child: GoogleButton(label: label, onPressed: onPressed),
      ),
    ),
  ),
);

void main() {
  group('GoogleButton', () {
    testWidgets('shows a Google logo beside the existing label', (
      tester,
    ) async {
      const label = 'Masuk dengan Google';
      await tester.pumpWidget(_app(label: label, onPressed: () {}));

      expect(find.text(label), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('exposes only its visible label as the button name', (
      tester,
    ) async {
      const label = 'Lanjutkan dengan Google';
      await tester.pumpWidget(_app(label: label, onPressed: () {}));
      final handle = tester.ensureSemantics();
      try {
        final semantics = tester.getSemantics(find.byType(OutlinedButton));
        expect(semantics.label, label);
        final flags = semantics.getSemanticsData().flagsCollection;
        expect(flags.isButton, isTrue);
        expect(flags.isEnabled, Tristate.isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('exposes its disabled state', (tester) async {
      const label = 'Aktifkan dengan Google';
      await tester.pumpWidget(_app(label: label, onPressed: null));
      final handle = tester.ensureSemantics();
      try {
        final semantics = tester.getSemantics(find.byType(OutlinedButton));
        expect(semantics.label, label);
        final flags = semantics.getSemanticsData().flagsCollection;
        expect(flags.isEnabled, Tristate.isFalse);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('can receive keyboard focus', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        _app(label: 'Masuk dengan Google', onPressed: () => pressed = true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, isTrue);
    });

    testWidgets('wraps the label at 200 percent text scale without overflow', (
      tester,
    ) async {
      const label = 'Lanjutkan menggunakan akun Google';
      await pumpAtLargeText(
        tester,
        _app(label: label, onPressed: () {}, width: 220),
      );

      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      final lineCount = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: label.length),
          )
          .map((box) => box.top)
          .toSet()
          .length;
      expect(lineCount, greaterThan(1));
      expect(
        tester.getRect(find.byType(OutlinedButton)).right,
        lessThanOrEqualTo(360),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('meets shared accessibility guidelines', (tester) async {
      await tester.pumpWidget(
        _app(label: 'Masuk dengan Google', onPressed: () {}),
      );

      await expectMeetsA11yGuidelines(tester);
    });
  });
}
