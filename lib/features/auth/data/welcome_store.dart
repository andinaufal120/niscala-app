import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage();
const _completionKey = 'welcome_completed';

Future<bool> hasCompletedWelcome() async {
  try {
    return await _storage.read(key: _completionKey) == 'true';
  } on Exception {
    return false;
  }
}

Future<void> completeWelcome() =>
    _storage.write(key: _completionKey, value: 'true');
