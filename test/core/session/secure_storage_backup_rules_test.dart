import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _secureStoragePreferences = [
  'FlutterSecureStorage.xml',
  'FlutterSecureKeyStorage.xml',
  'FlutterSecureStorage.xml.bak',
  'FlutterSecureKeyStorage.xml.bak',
];

String _requiredAttribute(String element, String attribute) {
  final match = RegExp('$attribute="([^"]+)"').firstMatch(element);
  expect(match, isNotNull, reason: 'missing $attribute');
  return match!.group(1)!;
}

String _applicationElement(String manifest) {
  final match = RegExp(r'<application\b[^>]*>', dotAll: true).firstMatch(
    manifest,
  );
  expect(match, isNotNull, reason: 'manifest has no application element');
  return match!.group(0)!;
}

String _readRulesFor(String manifest, String attribute) {
  final reference = _requiredAttribute(_applicationElement(manifest), attribute);
  final match = RegExp(r'^@xml/([A-Za-z0-9_]+)$').firstMatch(reference);
  expect(match, isNotNull, reason: '$attribute must reference an XML resource');
  return File(
    'android/app/src/main/res/xml/${match!.group(1)}.xml',
  ).readAsStringSync();
}

String _section(String rules, String section) {
  final match = RegExp(
    '<$section\\b[^>]*>(.*?)</$section>',
    dotAll: true,
  ).firstMatch(rules);
  expect(match, isNotNull, reason: 'missing <$section> rules');
  return match!.group(1)!;
}

void _expectExcluded(String section, String preferenceFile) {
  final hasExclusion = RegExp(
    r'<exclude\b(?=[^>]*\bdomain="sharedpref")(?=[^>]*\bpath="'
    '${RegExp.escape(preferenceFile)}'
    r'")[^>]*/?>',
  ).hasMatch(section);
  expect(
    hasExclusion,
    isTrue,
    reason: '$preferenceFile must be excluded from shared preferences backup',
  );
}

void _expectSecureStorageExcluded(String section) {
  for (final path in _secureStoragePreferences) {
    _expectExcluded(section, path);
  }
}

void main() {
  group('Android backup policy', () {
    test('disables legacy backup and declares both rule resources', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final application = _applicationElement(manifest);

      expect(_requiredAttribute(application, 'android:allowBackup'), 'false');
      expect(
        _requiredAttribute(application, 'android:fullBackupContent'),
        startsWith('@xml/'),
      );
      expect(
        _requiredAttribute(application, 'android:dataExtractionRules'),
        startsWith('@xml/'),
      );
    });

    test('excludes secure storage from legacy cloud backup', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final rules = _readRulesFor(manifest, 'android:fullBackupContent');

      _expectSecureStorageExcluded(rules);
    });

    test('excludes secure storage from modern cloud backup and device transfer', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      final rules = _readRulesFor(manifest, 'android:dataExtractionRules');

      _expectSecureStorageExcluded(_section(rules, 'cloud-backup'));
      _expectSecureStorageExcluded(_section(rules, 'device-transfer'));
    });
  });
}
