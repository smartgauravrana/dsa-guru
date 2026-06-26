import 'dart:convert';

import 'package:http/http.dart' as http;

/// HTTP client for the Fastify content API. The base URL is supplied at build
/// time via `--dart-define=API_BASE_URL=...`; when empty (the default), the
/// repository skips the network and uses bundled assets instead.
class ApiClient {
  ApiClient({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ??
            const String.fromEnvironment('API_BASE_URL', defaultValue: ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  bool get isConfigured => baseUrl.isNotEmpty;

  /// Fetches and decodes JSON at [path]. Throws on any non-200 / network error;
  /// callers are expected to fall back to bundled assets.
  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final res = await _client.get(uri).timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) {
      throw Exception('GET $path failed: ${res.statusCode}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
