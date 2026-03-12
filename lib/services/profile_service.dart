import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  static final _supabase = Supabase.instance.client;

  static User? get currentUser => _supabase.auth.currentUser;

  static String get email => currentUser?.email ?? 'Tidak diketahui';
  static String get userId => currentUser?.id ?? '-';

  static Future<Map<String, dynamic>?> getMyProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return data;
  }

  static Future<void> updateMyProfile({
    String? fullName,
    String? username,
    String? location,
    String? phone,
    String? avatarUrl,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Not logged in');

    final updates = <String, dynamic>{};
    if (fullName != null) updates['full_name'] = fullName;
    if (username != null) updates['username'] = username;
    if (location != null) updates['location'] = location;
    if (phone != null) updates['phone'] = phone;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    if (updates.isEmpty) return;

    await _supabase.from('profiles').update(updates).eq('id', user.id);
  }

  /// Upload avatar ke Storage bucket `avatars` -> return public URL + cache buster
  static Future<String> uploadAvatar({
    required Uint8List bytes,
    String ext = 'jpg',
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Not logged in');

    final path = '${user.id}/avatar.$ext';

    await _supabase.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
            cacheControl: '60',
          ),
        );

    final url = _supabase.storage.from('avatars').getPublicUrl(path);

    // cache buster supaya avatar langsung ke-refresh
    return '$url?v=${DateTime.now().millisecondsSinceEpoch}';
  }

  static Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}