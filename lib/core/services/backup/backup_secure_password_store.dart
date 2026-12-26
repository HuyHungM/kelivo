import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BackupKeychainUnavailable implements Exception {
  const BackupKeychainUnavailable();
}

/// One device-only credential, isolated from server credentials and exports.
class BackupSecurePasswordStore {
  const BackupSecurePasswordStore({this.namespace});
  final String? namespace;
  String get _key => namespace == null ? key : '$key.$namespace';
  static const key = 'kelivo.backup.encryption_password';
  static const _store = FlutterSecureStorage();

  Future<String?> read() async {
    try {
      return await _store.read(key: _key);
    } catch (_) {
      throw const BackupKeychainUnavailable();
    }
  }

  Future<void> remember(String password) async {
    try {
      await _store.write(key: _key, value: password);
      if (await read() != password) throw const BackupKeychainUnavailable();
    } catch (_) {
      throw const BackupKeychainUnavailable();
    }
  }

  Future<void> forget() async {
    try {
      await _store.delete(key: _key);
    } catch (_) {
      throw const BackupKeychainUnavailable();
    }
  }
}
