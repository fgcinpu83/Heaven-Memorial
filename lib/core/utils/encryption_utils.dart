import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/foundation.dart';

import '../errors/exceptions.dart';

/// AES-256-CBC encryption utilities for document vault.
class EncryptionUtils {
  EncryptionUtils._();

  static const int _keyLength = 32; // 256-bit
  static const int _ivLength = 16;  // 128-bit

  // ── Key Generation ───────────────────────────────────────

  /// Generates a cryptographically random 256-bit key encoded as base64.
  static String generateKey() {
    final random = Random.secure();
    final keyBytes = Uint8List.fromList(
      List<int>.generate(_keyLength, (_) => random.nextInt(256)),
    );
    return base64Url.encode(keyBytes);
  }

  /// Derives an [enc.Key] from a base64-encoded key string.
  static enc.Key _keyFromBase64(String base64Key) {
    final keyBytes = base64Url.decode(base64Url.normalize(base64Key));
    if (keyBytes.length != _keyLength) {
      throw const EncryptionException(
        message: 'Invalid key length. Expected 256-bit key.',
      );
    }
    return enc.Key(keyBytes);
  }

  // ── Encrypt ──────────────────────────────────────────────

  /// Encrypts [plainBytes] using AES-256-CBC with a random IV.
  /// Returns base64-encoded string: [iv (16 bytes) + ciphertext].
  static String encryptBytes(Uint8List plainBytes, String base64Key) {
    try {
      final key = _keyFromBase64(base64Key);
      final iv = enc.IV.fromSecureRandom(_ivLength);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      final encrypted = encrypter.encryptBytes(plainBytes, iv: iv);

      // Prepend IV to ciphertext so it can be recovered during decryption
      final combined = Uint8List(_ivLength + encrypted.bytes.length)
        ..setRange(0, _ivLength, iv.bytes)
        ..setRange(_ivLength, _ivLength + encrypted.bytes.length,
            encrypted.bytes);

      return base64Url.encode(combined);
    } catch (e) {
      throw EncryptionException(message: 'Encryption failed: $e');
    }
  }

  /// Decrypts a base64-encoded string produced by [encryptBytes].
  static Uint8List decryptBytes(String base64Payload, String base64Key) {
    try {
      final key = _keyFromBase64(base64Key);
      final combined = base64Url.decode(base64Url.normalize(base64Payload));

      final ivBytes = combined.sublist(0, _ivLength);
      final cipherBytes = combined.sublist(_ivLength);

      final iv = enc.IV(Uint8List.fromList(ivBytes));
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      final encrypted = enc.Encrypted(Uint8List.fromList(cipherBytes));

      return Uint8List.fromList(encrypter.decryptBytes(encrypted, iv: iv));
    } catch (e) {
      throw EncryptionException(message: 'Decryption failed: $e');
    }
  }

  /// Convenience: encrypt a plain-text string.
  static String encryptString(String plainText, String base64Key) {
    return encryptBytes(
      Uint8List.fromList(utf8.encode(plainText)),
      base64Key,
    );
  }

  /// Convenience: decrypt back to a plain-text string.
  static String decryptString(String base64Payload, String base64Key) {
    final bytes = decryptBytes(base64Payload, base64Key);
    return utf8.decode(bytes);
  }

  // ── Compute (isolate-safe) ───────────────────────────────

  /// Encrypts large byte arrays in an isolate to avoid UI jank.
  static Future<String> encryptBytesIsolate(
    Uint8List plainBytes,
    String base64Key,
  ) {
    return compute(
      _encryptInIsolate,
      _EncryptArgs(plainBytes: plainBytes, key: base64Key),
    );
  }

  static String _encryptInIsolate(_EncryptArgs args) =>
      encryptBytes(args.plainBytes, args.key);
}

class _EncryptArgs {
  const _EncryptArgs({required this.plainBytes, required this.key});
  final Uint8List plainBytes;
  final String key;
}
