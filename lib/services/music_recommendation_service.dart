import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class MusicRecommendationService {
  // project-ref kamu
  static const String _projectRef = 'zqtnsjpkzmzvqjzuwrvy';

  // anonKey Supabase kamu (ambil dari main.dart / dashboard). Jangan share ke publik.
  static const String _anonKey = 'PASTE_ANON_KEY_KAMU_DI_SINI';

  static Future<List<Map<String, dynamic>>> recommend({
    required int mood,
    int limit = 12,
  }) async {
    final jwt = Supabase.instance.client.auth.currentSession?.accessToken;

    final url = Uri.parse(
      'https://$_projectRef.functions.supabase.co/music_recommendations',
    );

    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'apikey': _anonKey,
        if (jwt != null) 'Authorization': 'Bearer $jwt',
      },
      body: jsonEncode({'mood': mood, 'limit': limit}),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('music_recommendations ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final tracks = (data['tracks'] as List?) ?? [];
    return List<Map<String, dynamic>>.from(tracks);
  }
}