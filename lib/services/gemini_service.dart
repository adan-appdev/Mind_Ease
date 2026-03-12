import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class GeminiService {
  static const String _projectRef = 'zqtnsjpkzmzvqjzuwrvy';

  // pakai anonKey yang sama seperti di main.dart
  static const String _anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpxdG5zanBrem16dnFqenV3cnZ5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkxNjUyNDUsImV4cCI6MjA4NDc0MTI0NX0.Ue0tUPD_eNIWnwulCLYruE9m3hMIqDzB5g97gqD-NXk';

  static Future<String> reply(String message) async {
    final session = Supabase.instance.client.auth.currentSession;
    final jwt = session?.accessToken;

    final url = Uri.parse(
      'https://$_projectRef.functions.supabase.co/gemini_chat',
    );

    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'apikey': _anonKey,
        if (jwt != null) 'Authorization': 'Bearer $jwt',
      },
      body: jsonEncode({'message': message}),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('gemini_chat failed ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['reply'] ?? '').toString();
  }
}