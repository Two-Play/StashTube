import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/server_config.dart';

/// What a server's QR code holds (19.6): its address, name and, only if the
/// user chose so, its API key. Never a username, password or user info in
/// the address.
///
/// As text: `stashtube://server?v=1&url=...&name=...&key=...`.
@immutable
class ServerQr {
  const ServerQr({required this.url, this.name, this.apiKey});

  final String url;
  final String? name;
  final String? apiKey;

  static const _scheme = 'stashtube';
  static const _host = 'server';
  static const _version = '1';

  /// The code for [server]; with [includeKey] its API key too.
  factory ServerQr.of(ServerProfile server, {bool includeKey = false}) => ServerQr(
        url: ServerConfig.withoutUserInfo(server.baseUrl),
        name: server.name,
        apiKey: includeKey && (server.apiKey?.isNotEmpty ?? false) ? server.apiKey : null,
      );

  String encode() => Uri(
        scheme: _scheme,
        host: _host,
        queryParameters: {'v': _version, 'url': url, 'name': ?name, 'key': ?apiKey},
      ).toString();

  /// Reads a scanned code: one of ours, or just a server's web address.
  /// Null for anything else.
  static ServerQr? tryParse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null) return null;
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      final url = _address(text);
      return url == null ? null : ServerQr(url: url);
    }
    if (uri.scheme != _scheme || uri.host != _host) return null;
    final Map<String, String> query;
    try {
      query = uri.queryParameters;
    } catch (_) {
      // Broken percent encoding.
      return null;
    }
    final url = _address(query['url'] ?? '');
    if (query['v'] != _version || url == null) return null;
    String? filled(String key) {
      final value = query[key]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    return ServerQr(url: url, name: filled('name'), apiKey: filled('key'));
  }

  /// The address as the login takes it, without user info: a code has no
  /// business carrying any, and `http://trusted@other.host` misleads.
  static String? _address(String text) {
    if (!text.contains('://')) return null;
    final url = ServerConfig.normalizeUrl(text);
    return url == null ? null : ServerConfig.withoutUserInfo(url);
  }
}

enum QrScanError {
  /// The camera permission was refused.
  denied,

  /// No camera, or it can't be opened.
  unavailable,
}

class QrScanException implements Exception {
  const QrScanException(this.error);

  final QrScanError error;
}

/// The camera looking for a QR code; replaced in tests.
abstract interface class QrScanner {
  /// The text of the first code seen, or null if the user gave up. [hint] is
  /// shown over the camera, [cancel] on the button back.
  Future<String?> scan({required String hint, required String cancel});
}

/// Native scanners on `stash/qrscan`: AVFoundation on iOS, ZXing on Android
/// (no Google services, so it is in the F-Droid build too).
class PlatformQrScanner implements QrScanner {
  const PlatformQrScanner();

  static const _channel = MethodChannel('stash/qrscan');

  @override
  Future<String?> scan({required String hint, required String cancel}) async {
    try {
      return await _channel.invokeMethod<String>('scan', {'hint': hint, 'cancel': cancel});
    } on PlatformException catch (e) {
      throw QrScanException(e.code == 'denied' ? QrScanError.denied : QrScanError.unavailable);
    } on MissingPluginException {
      throw const QrScanException(QrScanError.unavailable);
    }
  }
}

final qrScannerProvider = Provider<QrScanner>((ref) => const PlatformQrScanner());
