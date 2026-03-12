import 'package:supabase_flutter/supabase_flutter.dart';

final SupabaseClient supabase = Supabase.instance.client;

class MoodService {
  static Future<void> addMood({
    required int mood,
    String? note,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await supabase.from('moods').insert({
      'user_id': user.id,
      'mood': mood,
      'note': note,
    });
  }

  static Future<List<Map<String, dynamic>>> getMoodHistory() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final data = await supabase
        .from('moods')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  /// ✅ Ambil mood hari ini (robust untuk timestamptz + web)
  static Future<int?> getTodayMood() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final data = await supabase
        .from('moods')
        .select('mood, created_at')
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(1);

    if (data.isEmpty) return null;

    final createdAt = DateTime.parse(data.first['created_at']).toLocal();
    final now = DateTime.now();

    final isToday = createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;

    if (!isToday) return null;

    final v = data.first['mood'];
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  /// ✅ Selalu 7 nilai (hari kosong = 0), urut dari paling lama -> terbaru
  static Future<List<int>> getWeeklyMoods() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));

    final data = await supabase
        .from('moods')
        .select('mood, created_at')
        .eq('user_id', user.id)
        .gte('created_at', start.toUtc().toIso8601String())
        .order('created_at', ascending: false);

    // ambil mood TERBARU per hari
    final Map<String, int> moodPerDay = {};
    for (final item in data) {
      final created = DateTime.parse(item['created_at']).toLocal();
      final key = '${created.year}-${created.month}-${created.day}';

      if (moodPerDay.containsKey(key)) continue; // sudah ada yang terbaru

      final v = item['mood'];
      final mood = (v is int) ? v : (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;
      moodPerDay[key] = mood;
    }

    // build 7 hari dari start..now
    final List<int> result = [];
    for (int i = 0; i < 7; i++) {
      final day = DateTime(start.year, start.month, start.day).add(Duration(days: i));
      final key = '${day.year}-${day.month}-${day.day}';
      result.add(moodPerDay[key] ?? 0);
    }

    return result;
  }

  static Future<int> getMoodStreak() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final today = DateTime.now();
    int streak = 0;

    for (int i = 0; i < 365; i++) {
      final dayStart = DateTime(today.year, today.month, today.day).subtract(Duration(days: i));
      final dayEnd = dayStart.add(const Duration(days: 1));

      final data = await supabase
          .from('moods')
          .select('id')
          .eq('user_id', user.id)
          .gte('created_at', dayStart.toUtc().toIso8601String())
          .lt('created_at', dayEnd.toUtc().toIso8601String())
          .limit(1);

      if (data.isEmpty) break;
      streak++;
    }
    return streak;
  }
}