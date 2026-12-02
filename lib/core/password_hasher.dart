import 'dart:convert';
import 'dart:math';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/argon2.dart';

/// RFC-compatible Argon2id password storage. Passwords are never persisted in plaintext.
///
/// Uses PointyCastle's Argon2BytesGenerator directly. The `argon2` package pins
/// an SDK constraint <3.0.0 and cannot resolve on Dart 3, so it was dropped.
/// Parameters are identical to the previous implementation, so the stored
/// hash format keeps verifying: Argon2id, version 13, 3 iterations,
/// 64 MiB memory (2^16), 1 lane, 32-byte output.
class PasswordHasher {
  static const minimumLength = 10;

  static Argon2Parameters _params(Uint8List salt) => Argon2Parameters(
        Argon2Parameters.ARGON2_id,
        salt,
        desiredKeyLength: 32,
        version: Argon2Parameters.ARGON2_VERSION_13,
        iterations: 3,
        memoryPowerOf2: 16,
        lanes: 1,
      );

  static Uint8List _derive(String password, Uint8List salt) {
    final generator = Argon2BytesGenerator()..init(_params(salt));
    return generator.process(Uint8List.fromList(utf8.encode(password)));
  }

  Future<String> hash(String password) async {
    if (password.length < minimumLength) {
      throw ArgumentError('كلمة المرور يجب ألا تقل عن $minimumLength أحرف');
    }
    final salt = Uint8List.fromList(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    final output = await Isolate.run(() => base64Encode(_derive(password, salt)));
    return 'argon2id|v19|m65536t3p1|${base64Encode(salt)}|$output';
  }

  Future<bool> verify(String password, String encoded) async {
    try {
      final parts = encoded.split('|');
      if (parts.length != 5 || parts[0] != 'argon2id') return false;
      final salt = base64Decode(parts[3]);
      final expected = base64Decode(parts[4]);
      final actual = await Isolate.run(() => _derive(password, salt));
      var diff = actual.length ^ expected.length;
      for (var i = 0; i < actual.length && i < expected.length; i++) {
        diff |= actual[i] ^ expected[i];
      }
      return diff == 0;
    } catch (_) {
      return false;
    }
  }
}
