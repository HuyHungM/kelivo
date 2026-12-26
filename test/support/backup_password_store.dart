import 'package:Kelivo/core/services/backup/backup_secure_password_store.dart';

class TestBackupPasswordStore extends BackupSecurePasswordStore {
  bool available = true;
  bool readable = true;
  String? value;
  @override
  Future<String?> read() async {
    if (!available || !readable) throw const BackupKeychainUnavailable();
    return value;
  }

  @override
  Future<void> remember(String password) async {
    if (!available) throw const BackupKeychainUnavailable();
    value = password;
  }

  @override
  Future<void> forget() async {
    if (!available) throw const BackupKeychainUnavailable();
    value = null;
  }
}
