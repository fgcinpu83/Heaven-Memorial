import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';

/// Handles sensitive data storage using flutter_secure_storage.
/// Used for the AES encryption key and other secrets.
class SecureStorageDatasource {
  SecureStorageDatasource(this._storage);

  final FlutterSecureStorage _storage;

  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  // ── Encryption Key ───────────────────────────────────────

  Future<void> saveEncryptionKey(String key) async {
    try {
      await _storage.write(
        key: AppConstants.encryptionKeySecret,
        value: key,
        aOptions: _androidOptions,
      );
    } catch (e) {
      throw const StorageException(message: 'Failed to save encryption key.');
    }
  }

  Future<String?> getEncryptionKey() async {
    try {
      return await _storage.read(
        key: AppConstants.encryptionKeySecret,
        aOptions: _androidOptions,
      );
    } catch (e) {
      throw const StorageException(message: 'Failed to read encryption key.');
    }
  }

  // ── Generic Key-Value ────────────────────────────────────

  Future<void> write(String key, String value) async {
    try {
      await _storage.write(
        key: key,
        value: value,
        aOptions: _androidOptions,
      );
    } catch (e) {
      throw StorageException(message: 'Failed to write secure value: $e');
    }
  }

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key, aOptions: _androidOptions);
    } catch (e) {
      throw StorageException(message: 'Failed to read secure value: $e');
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key, aOptions: _androidOptions);
    } catch (e) {
      throw StorageException(message: 'Failed to delete secure value: $e');
    }
  }

  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll(aOptions: _androidOptions);
    } catch (e) {
      throw const StorageException(
          message: 'Failed to clear secure storage.');
    }
  }
}
