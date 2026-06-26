import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/curriculum.dart';
import '../models/content.dart';
import '../models/pattern.dart';
import '../services/api_client.dart';

/// Serves curriculum, topics and patterns. Prefers the network API when it is
/// configured and reachable; otherwise falls back to JSON bundled in assets so
/// the app works fully offline on first run.
class ContentRepository {
  ContentRepository(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> _load(String apiPath, String assetPath) async {
    if (_api.isConfigured) {
      try {
        return await _api.getJson(apiPath);
      } catch (_) {
        // fall through to bundled assets
      }
    }
    final raw = await rootBundle.loadString(assetPath);
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<Curriculum> getCurriculum() async {
    final json = await _load('/curriculum', 'assets/data/curriculum.json');
    return Curriculum.fromJson(json);
  }

  /// The problem bank, shaped exactly like the curriculum (tracks → pattern
  /// collections). Collections are Topic-shaped with no lessons.
  Future<Curriculum> getBank() async {
    final json = await _load('/bank', 'assets/data/bank.json');
    return Curriculum.fromJson(json);
  }

  Future<Topic> getTopic(String id) async {
    final json =
        await _load('/topics/$id', 'assets/data/topics/$id.json');
    return Topic.fromJson(json);
  }

  Future<List<Pattern>> getPatterns() async {
    final json = await _load('/patterns', 'assets/data/patterns.json');
    return (json['patterns'] as List<dynamic>? ?? [])
        .map((e) => Pattern.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
