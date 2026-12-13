import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/theme.dart';

void main() {
  testWidgets('a long field error remains fully visible at 200% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final message = errorMessageFor(
      const ApiFailure(code: 'PASSWORD_TOO_COMMON', field: 'password'),
    );
    expect(message, 'Kata sandi terlalu umum. Pilih kata sandi lain.');

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(2),
          ),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(decoration: InputDecoration(errorText: message)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final error = find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText() == message,
    );
    expect(error, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(error);
    final painter = TextPainter(
      text: paragraph.text,
      textDirection: TextDirection.ltr,
      textScaler: const TextScaler.linear(2),
    )..layout(maxWidth: paragraph.size.width);
    addTearDown(painter.dispose);
    expect(painter.computeLineMetrics().length, greaterThan(1));
    expect(paragraph.size.height, greaterThanOrEqualTo(painter.height));
    expect(tester.takeException(), isNull);
  });
}
