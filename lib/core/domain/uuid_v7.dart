import 'dart:math';
import 'dart:typed_data';

/// Pure-Dart RFC 9562 `UUIDv7` generator (`xxxxxxxx-xxxx-7xxx-yxxx-xxxxxxxxxxxx`).
///
/// Encodes a 48-bit Unix epoch millisecond timestamp followed by version `7`,
/// 12 random bits, RFC 9562 variant `10xx`, and 62 random bits so client-created
/// viewing logs sort naturally while remaining globally unique offline.
abstract final class UuidV7 {
  static final Random _secureRandom = Random.secure();
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  static String generate({DateTime? now, Random? random}) {
    final Random rng = random ?? _secureRandom;
    final int timestampMs = (now ?? DateTime.now().toUtc())
        .millisecondsSinceEpoch
        .clamp(0, 0xFFFFFFFFFFFF);

    final Uint8List bytes = Uint8List(16);
    // 48-bit big-endian Unix timestamp in milliseconds
    bytes[0] = (timestampMs >> 40) & 0xFF;
    bytes[1] = (timestampMs >> 32) & 0xFF;
    bytes[2] = (timestampMs >> 24) & 0xFF;
    bytes[3] = (timestampMs >> 16) & 0xFF;
    bytes[4] = (timestampMs >> 8) & 0xFF;
    bytes[5] = timestampMs & 0xFF;

    for (int i = 6; i < 16; i++) {
      bytes[i] = rng.nextInt(256);
    }

    // Version 7 (0111xxxx)
    bytes[6] = (bytes[6] & 0x0F) | 0x70;
    // RFC 9562 Variant (10xxxxxx)
    bytes[8] = (bytes[8] & 0x3F) | 0x80;

    return _formatUuidBytes(bytes);
  }

  static bool isValidUuid(String candidate) {
    return candidate.length == 36 && _uuidPattern.hasMatch(candidate);
  }

  static String _formatUuidBytes(Uint8List bytes) {
    const String hex = '0123456789abcdef';
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      final int byte = bytes[i];
      buffer.write(hex[(byte >> 4) & 0x0F]);
      buffer.write(hex[byte & 0x0F]);
    }
    return buffer.toString();
  }
}
