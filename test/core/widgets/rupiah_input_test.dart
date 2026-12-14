import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niscala/core/widgets/rupiah_input.dart';

TextEditingValue _atEnd(String text) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: text.length),
);

void main() {
  const formatter = RupiahInputFormatter();

  test('accepts whole digits and correctly grouped rupiah', () {
    for (final (input, display, amount) in [
      ('1000000', '1.000.000', 1000000),
      ('1.000.000', '1.000.000', 1000000),
      ('12.345', '12.345', 12345),
    ]) {
      expect(
        formatter.formatEditUpdate(TextEditingValue.empty, _atEnd(input)),
        _atEnd(display),
      );
      expect(parseRupiahInput(input), amount);
    }
  });

  for (final invalid in ['1.50', '123.45', '12.34.567', '1..000', '1.000.']) {
    test('rejects invalid grouping $invalid and keeps old input', () {
      const previous = TextEditingValue(
        text: '1.000.000',
        selection: TextSelection(baseOffset: 0, extentOffset: 9),
      );
      final paste = _atEnd(invalid);

      expect(
        formatter.formatEditUpdate(TextEditingValue.empty, paste),
        TextEditingValue.empty,
      );
      expect(formatter.formatEditUpdate(previous, paste), previous);
      expect(parseRupiahInput(invalid), isNull);
    });
  }

  for (final invalid in [
    '−500',
    '1e3',
    '1E3',
    '－500',
    '﹣500',
    '＋500',
    '10٫5',
  ]) {
    test('rejects ambiguous pasted amount $invalid and keeps old input', () {
      const previous = TextEditingValue(
        text: '1.000.000',
        selection: TextSelection(baseOffset: 0, extentOffset: 9),
      );
      final paste = _atEnd(invalid);

      expect(
        formatter.formatEditUpdate(TextEditingValue.empty, paste),
        TextEditingValue.empty,
      );
      expect(formatter.formatEditUpdate(previous, paste), previous);
      expect(parseRupiahInput(invalid), isNull);
    });
  }

  test('regroups when a digit is typed after an existing separator', () {
    expect(
      formatter.formatEditUpdate(_atEnd('12.345'), _atEnd('12.3456')),
      _atEnd('123.456'),
    );
  });

  test('regroups after backspace at the end and keeps the caret there', () {
    expect(
      formatter.formatEditUpdate(_atEnd('12.345'), _atEnd('12.34')),
      _atEnd('1.234'),
    );
  });

  test('regroups when a digit next to a separator is deleted', () {
    const before = TextEditingValue(
      text: '1.000.000',
      selection: TextSelection.collapsed(offset: 5),
    );
    const after = TextEditingValue(
      text: '1.00.000',
      selection: TextSelection.collapsed(offset: 4),
    );

    expect(
      formatter.formatEditUpdate(before, after),
      const TextEditingValue(
        text: '100.000',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );
  });
}
