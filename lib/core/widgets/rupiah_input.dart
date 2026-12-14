import 'package:flutter/services.dart';

final _disallowedWholeRupiahSigns = RegExp(r'[-+,−－﹣＋٫]');
final _scientificNotation = RegExp(r'[0-9][eE][0-9]');

/// Groups rupiah digits with Indonesian thousands separators while editing.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_hasDisallowedWholeRupiahNotation(newValue.text)) return oldValue;
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }

    final insertedText = _insertedText(oldValue, newValue);
    final groupingText = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
    if (insertedText.length > 1 &&
        insertedText.contains('.') &&
        !_hasValidGrouping(groupingText)) {
      return oldValue;
    }

    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final formatted = _groupDigits(digits);
    final selectionOffset = newValue.selection.extentOffset
        .clamp(0, newValue.text.length)
        .toInt();
    final cursorDigits = newValue.text
        .substring(0, selectionOffset)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    var cursor = 0;
    var seenDigits = 0;
    while (cursor < formatted.length && seenDigits < cursorDigits) {
      final codeUnit = formatted.codeUnitAt(cursor);
      if (codeUnit >= 48 && codeUnit <= 57) seenDigits++;
      cursor++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// Parses grouped or ungrouped rupiah text into its integer API value.
int? parseRupiahInput(String value) {
  if (_hasDisallowedWholeRupiahNotation(value)) return null;
  final groupingText = value.replaceAll(RegExp(r'[^0-9.]'), '');
  if (groupingText.contains('.') && !_hasValidGrouping(groupingText)) {
    return null;
  }
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? null : int.tryParse(digits);
}

/// Formats an optional API amount for a rupiah input field.
String formatRupiahInput(int? amount) =>
    amount == null ? '' : _groupDigits('$amount');

String _groupDigits(String digits) {
  if (digits.length <= 3) return digits;
  final firstGroupLength = digits.length % 3 == 0 ? 3 : digits.length % 3;
  final groups = <String>[digits.substring(0, firstGroupLength)];
  for (var index = firstGroupLength; index < digits.length; index += 3) {
    groups.add(digits.substring(index, index + 3));
  }
  return groups.join('.');
}

String _insertedText(TextEditingValue oldValue, TextEditingValue newValue) {
  final oldSelection = oldValue.selection;
  final newSelection = newValue.selection;
  if (oldSelection.isValid && newSelection.isValid) {
    final start = oldSelection.start.clamp(0, oldValue.text.length).toInt();
    final end = newSelection.extentOffset;
    if (start <= newValue.text.length &&
        end >= start &&
        end <= newValue.text.length) {
      return newValue.text.substring(start, end);
    }
  }

  var prefixLength = 0;
  while (prefixLength < oldValue.text.length &&
      prefixLength < newValue.text.length &&
      oldValue.text.codeUnitAt(prefixLength) ==
          newValue.text.codeUnitAt(prefixLength)) {
    prefixLength++;
  }
  var suffixLength = 0;
  while (suffixLength < oldValue.text.length - prefixLength &&
      suffixLength < newValue.text.length - prefixLength &&
      oldValue.text.codeUnitAt(oldValue.text.length - suffixLength - 1) ==
          newValue.text.codeUnitAt(newValue.text.length - suffixLength - 1)) {
    suffixLength++;
  }
  return newValue.text.substring(
    prefixLength,
    newValue.text.length - suffixLength,
  );
}

bool _hasValidGrouping(String value) =>
    RegExp(r'^[0-9]{1,3}(?:\.[0-9]{3})+$').hasMatch(value);

bool _hasDisallowedWholeRupiahNotation(String value) =>
    _disallowedWholeRupiahSigns.hasMatch(value) ||
    _scientificNotation.hasMatch(value);
