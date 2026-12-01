import 'dart:math';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio puro de Google Authenticator (TOTP RFC 6238 / HMAC-SHA1) para Web.
/// Compatible con Google Authenticator, Microsoft Authenticator y Authy.
class GoogleAuthenticatorService {
  static const String _secretPrefix = 'gestopago_ga_secret_';
  static const String _enabledPrefix = 'gestopago_ga_enabled_';
  static const String _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  static const int periodSeconds = 30;
  static const int codeDigits = 6;

  static String _normalizeEmail(String email) {
    final clean = email.trim().toLowerCase();
    return clean.isEmpty ? 'usuario@gestopago.com' : clean;
  }

  /// Genera una clave secreta aleatoria de 20 bytes codificada en Base32 (32 caracteres)
  static String generateSecret({int byteLength = 20}) {
    final random = Random.secure();
    final bytes = Uint8List(byteLength);
    for (int i = 0; i < byteLength; i++) {
      bytes[i] = random.nextInt(256);
    }
    return base32Encode(bytes);
  }

  /// Obtiene la clave secreta del usuario o genera y guarda una nueva si no existe
  static Future<String> getOrCreateSecret(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_secretPrefix${_normalizeEmail(email)}';
    final existing = prefs.getString(key);
    if (existing != null && existing.trim().isNotEmpty) {
      return existing.trim().toUpperCase();
    }
    final secret = generateSecret();
    await prefs.setString(key, secret);
    return secret;
  }

  /// Regenera la clave secreta del usuario y reinicia el estado de vinculación
  static Future<String> regenerateSecret(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final norm = _normalizeEmail(email);
    final secret = generateSecret();
    await prefs.setString('$_secretPrefix$norm', secret);
    await prefs.setBool('$_enabledPrefix$norm', false);
    return secret;
  }

  /// Indica si el usuario ya vinculó y confirmó su Google Authenticator en este navegador
  static Future<bool> isLinked(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_enabledPrefix${_normalizeEmail(email)}') ?? false;
  }

  /// Marca Google Authenticator como vinculado o desvinculado para el usuario
  static Future<void> setLinked(String email, bool linked) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_enabledPrefix${_normalizeEmail(email)}', linked);
  }

  /// Construye la URI oficial otpauth:// para escanear con Google Authenticator
  static String buildOtpAuthUri({
    required String email,
    required String secret,
    String issuer = 'GestoPago',
  }) {
    final cleanEmail = _normalizeEmail(email);
    final encodedIssuer = Uri.encodeComponent(issuer);
    final encodedAccount = Uri.encodeComponent(cleanEmail);
    final cleanSecret = secret.replaceAll(' ', '').toUpperCase();
    return 'otpauth://totp/$encodedIssuer:$encodedAccount'
        '?secret=$cleanSecret&issuer=$encodedIssuer&algorithm=SHA1&digits=$codeDigits&period=$periodSeconds';
  }

  /// Segundos restantes antes de que cambie el código TOTP actual (1..30)
  static int secondsRemaining([DateTime? now]) {
    final epochSec = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
    final elapsed = epochSec % periodSeconds;
    return periodSeconds - elapsed;
  }

  /// Genera el código TOTP de 6 dígitos para un secreto Base32 y tiempo dado
  static String generateCode(
    String base32Secret, {
    DateTime? time,
    int stepOffset = 0,
  }) {
    final keyBytes = base32Decode(base32Secret);
    final epochSec = (time ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
    final counterValue = (epochSec ~/ periodSeconds) + stepOffset;

    final counterBytes = Uint8List(8);
    var temp = counterValue;
    for (int i = 7; i >= 0; i--) {
      counterBytes[i] = temp & 0xFF;
      temp = temp ~/ 256;
    }

    final hmac = _hmacSha1(keyBytes, counterBytes);
    final offset = hmac[hmac.length - 1] & 0x0F;
    final binary = ((hmac[offset] & 0x7F) << 24) |
        ((hmac[offset + 1] & 0xFF) << 16) |
        ((hmac[offset + 2] & 0xFF) << 8) |
        (hmac[offset + 3] & 0xFF);

    final otp = binary % 1000000;
    return otp.toString().padLeft(codeDigits, '0');
  }

  /// Verifica un código TOTP de 6 dígitos permitiendo una tolerancia de ±1 intervalo (±30s)
  static bool verifyCode(
    String base32Secret,
    String inputCode, {
    DateTime? time,
    int window = 1,
  }) {
    final cleanCode = inputCode.replaceAll(RegExp(r'\s+'), '');
    if (cleanCode.length != codeDigits || int.tryParse(cleanCode) == null) {
      return false;
    }
    if (base32Secret.trim().isEmpty) return false;

    for (int offset = -window; offset <= window; offset++) {
      final expected = generateCode(base32Secret, time: time, stepOffset: offset);
      if (expected == cleanCode) {
        return true;
      }
    }
    return false;
  }

  /// Codifica bytes en Base32 (RFC 4648 sin padding)
  static String base32Encode(Uint8List data) {
    if (data.isEmpty) return '';
    final buffer = StringBuffer();
    int current = 0;
    int bits = 0;

    for (final byte in data) {
      current = (current << 8) | (byte & 0xFF);
      bits += 8;
      while (bits >= 5) {
        bits -= 5;
        final index = (current >> bits) & 0x1F;
        buffer.write(_base32Alphabet[index]);
      }
    }

    if (bits > 0) {
      final index = (current << (5 - bits)) & 0x1F;
      buffer.write(_base32Alphabet[index]);
    }
    return buffer.toString();
  }

  /// Decodifica una cadena Base32 (RFC 4648) a bytes
  static Uint8List base32Decode(String input) {
    final clean = input.replaceAll('=', '').replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final output = <int>[];
    int buffer = 0;
    int bitsLeft = 0;

    for (int i = 0; i < clean.length; i++) {
      final val = _base32Alphabet.indexOf(clean[i]);
      if (val < 0) continue;
      buffer = (buffer << 5) | val;
      bitsLeft += 5;
      if (bitsLeft >= 8) {
        bitsLeft -= 8;
        output.add((buffer >> bitsLeft) & 0xFF);
      }
    }
    return Uint8List.fromList(output);
  }

  /// HMAC-SHA1 según RFC 2104
  static Uint8List _hmacSha1(Uint8List key, Uint8List message) {
    const blockSize = 64;
    var keyBlock = Uint8List(blockSize);
    if (key.length > blockSize) {
      final hashed = _sha1(key);
      keyBlock.setRange(0, hashed.length, hashed);
    } else {
      keyBlock.setRange(0, key.length, key);
    }

    final oKeyPad = Uint8List(blockSize);
    final iKeyPad = Uint8List(blockSize);
    for (int i = 0; i < blockSize; i++) {
      oKeyPad[i] = keyBlock[i] ^ 0x5C;
      iKeyPad[i] = keyBlock[i] ^ 0x36;
    }

    final inner = Uint8List(blockSize + message.length);
    inner.setRange(0, blockSize, iKeyPad);
    inner.setRange(blockSize, inner.length, message);
    final innerHash = _sha1(inner);

    final outer = Uint8List(blockSize + innerHash.length);
    outer.setRange(0, blockSize, oKeyPad);
    outer.setRange(blockSize, outer.length, innerHash);
    return _sha1(outer);
  }

  /// SHA-1 puro en Dart seguro para Dart VM y Dart Web (JS 32-bit ops)
  static Uint8List _sha1(Uint8List data) {
    final bitLength = data.length * 8;
    final paddedLen = ((data.length + 8) ~/ 64 + 1) * 64;
    final padded = Uint8List(paddedLen);
    padded.setRange(0, data.length, data);
    padded[data.length] = 0x80;

    // Longitud en bits (64-bit big-endian)
    var lenTemp = bitLength;
    for (int i = paddedLen - 1; i >= paddedLen - 8; i--) {
      padded[i] = lenTemp & 0xFF;
      lenTemp = lenTemp ~/ 256;
    }

    int h0 = 0x67452301;
    int h1 = 0xEFCDAB89;
    int h2 = 0x98BADCFE;
    int h3 = 0x10325476;
    int h4 = 0xC3D2E1F0;

    final w = List<int>.filled(80, 0);

    for (int chunkStart = 0; chunkStart < paddedLen; chunkStart += 64) {
      for (int i = 0; i < 16; i++) {
        final idx = chunkStart + i * 4;
        w[i] = ((padded[idx] & 0xFF) << 24) |
            ((padded[idx + 1] & 0xFF) << 16) |
            ((padded[idx + 2] & 0xFF) << 8) |
            (padded[idx + 3] & 0xFF);
      }

      for (int i = 16; i < 80; i++) {
        final x = w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16];
        w[i] = _rotl32(x, 1);
      }

      int a = h0;
      int b = h1;
      int c = h2;
      int d = h3;
      int e = h4;

      for (int i = 0; i < 80; i++) {
        int f;
        int k;
        if (i < 20) {
          f = (b & c) | ((~b) & d);
          k = 0x5A827999;
        } else if (i < 40) {
          f = b ^ c ^ d;
          k = 0x6ED9EBA1;
        } else if (i < 60) {
          f = (b & c) | (b & d) | (c & d);
          k = 0x8F1BBCDC;
        } else {
          f = b ^ c ^ d;
          k = 0xCA62C1D6;
        }

        final temp = (_rotl32(a, 5) + f + e + k + w[i]) & 0xFFFFFFFF;
        e = d;
        d = c;
        c = _rotl32(b, 30);
        b = a;
        a = temp;
      }

      h0 = (h0 + a) & 0xFFFFFFFF;
      h1 = (h1 + b) & 0xFFFFFFFF;
      h2 = (h2 + c) & 0xFFFFFFFF;
      h3 = (h3 + d) & 0xFFFFFFFF;
      h4 = (h4 + e) & 0xFFFFFFFF;
    }

    final result = Uint8List(20);
    final words = [h0, h1, h2, h3, h4];
    for (int i = 0; i < 5; i++) {
      final word = words[i];
      result[i * 4] = (word >> 24) & 0xFF;
      result[i * 4 + 1] = (word >> 16) & 0xFF;
      result[i * 4 + 2] = (word >> 8) & 0xFF;
      result[i * 4 + 3] = word & 0xFF;
    }
    return result;
  }

  static int _rotl32(int value, int bits) {
    final v = value & 0xFFFFFFFF;
    return ((v << bits) & 0xFFFFFFFF) | (v >>> (32 - bits));
  }
}
