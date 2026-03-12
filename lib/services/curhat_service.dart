import 'package:supabase_flutter/supabase_flutter.dart';

class CurhatService {
  static final supabase = Supabase.instance.client;

  /// Ambil session aktif (<= 24 jam). Kalau tidak ada, buat baru.
  static Future<Map<String, dynamic>> getOrCreateActiveSession() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final latest = await supabase
        .from('chat_sessions')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(1);

    if (latest.isNotEmpty) {
      final createdAt = DateTime.parse(latest.first['created_at']).toLocal();
      final diff = DateTime.now().difference(createdAt);
      if (diff < const Duration(hours: 24)) {
        return Map<String, dynamic>.from(latest.first);
      }
    }

    final created = await supabase
        .from('chat_sessions')
        .insert({'user_id': user.id, 'title': null})
        .select()
        .single();

    return Map<String, dynamic>.from(created);
  }

  /// Buat session baru (manual) -> untuk tombol "New Chat"
  static Future<Map<String, dynamic>> createNewSession({String? title}) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final created = await supabase
        .from('chat_sessions')
        .insert({
          'user_id': user.id,
          'title': title,
        })
        .select()
        .single();

    return Map<String, dynamic>.from(created);
  }

  /// List history session
  static Future<List<Map<String, dynamic>>> getSessions() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final data = await supabase
        .from('chat_sessions')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  /// Ambil pesan berdasarkan session
  static Future<List<Map<String, dynamic>>> getMessages(String sessionId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final data = await supabase
        .from('curhat')
        .select()
        .eq('user_id', user.id)
        .eq('session_id', sessionId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  /// Tambah pesan ke session
  static Future<void> addMessage(
    String sessionId,
    String message, {
    required bool isAi,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await supabase.from('curhat').insert({
      'user_id': user.id,
      'session_id': sessionId,
      'message': message,
      'is_ai': isAi,
    });

    // set title dari pesan user pertama (biar history kayak ChatGPT)
    if (!isAi) {
      final session = await supabase
          .from('chat_sessions')
          .select('title')
          .eq('id', sessionId)
          .maybeSingle();

      final title = (session?['title'] ?? '').toString().trim();
      if (title.isEmpty) {
        final t = message.length > 32 ? '${message.substring(0, 32)}...' : message;
        await supabase
            .from('chat_sessions')
            .update({'title': t})
            .eq('id', sessionId);
      }
    }
  }

  /// Hapus 1 session (pesan2 ikut kehapus karena ON DELETE CASCADE)
  static Future<void> deleteSession(String sessionId) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await supabase
        .from('chat_sessions')
        .delete()
        .eq('id', sessionId)
        .eq('user_id', user.id);
  }
}