import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mind_ease_ui/services/profile_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // palette sama kayak chat
  static const _userGrad = LinearGradient(
    colors: [Color(0xFF00C2A8), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _aiGrad = LinearGradient(
    colors: [Color(0xFF4A66FF), Color(0xFF9C27B0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _location = TextEditingController();
  final _phone = TextEditingController();

  bool _loading = true;
  bool _saving = false;

  String? _currentAvatarUrl;
  Uint8List? _pickedBytes;
  String _pickedExt = 'jpg';

  Widget _glass({required Widget child, double radius = 18}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await ProfileService.getMyProfile();
    _fullName.text = (p?['full_name'] ?? '').toString();
    _username.text = (p?['username'] ?? '').toString();
    _location.text = (p?['location'] ?? '').toString();
    _phone.text = (p?['phone'] ?? '').toString();
    _currentAvatarUrl = p?['avatar_url']?.toString();

    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (file == null) return;

    final name = file.name.toLowerCase();
    final ext = name.endsWith('.png') ? 'png' : 'jpg';
    final bytes = await file.readAsBytes();

    if (!mounted) return;
    setState(() {
      _pickedExt = ext;
      _pickedBytes = bytes;
    });
  }

  String? _validateUsername(String username) {
    final u = username.trim();
    if (u.isEmpty) return 'Username tidak boleh kosong';
    if (u.length < 3) return 'Username minimal 3 karakter';
    final ok = RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(u);
    if (!ok) return 'Username hanya boleh huruf, angka, titik, underscore';
    return null;
  }

  Future<void> _save() async {
    final fullName = _fullName.text.trim();
    final username = _username.text.trim();
    final location = _location.text.trim();
    final phone = _phone.text.trim();

    final err = _validateUsername(username);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    setState(() => _saving = true);

    String? avatarUrlToSave;

    if (_pickedBytes != null) {
      try {
        avatarUrlToSave = await ProfileService.uploadAvatar(
          bytes: _pickedBytes!,
          ext: _pickedExt,
        );
      } on StorageException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload foto gagal: ${e.message}')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload foto gagal: $e')),
        );
      }
    }

    try {
      await ProfileService.updateMyProfile(
        fullName: fullName,
        username: username,
        location: location,
        phone: phone,
        avatarUrl: avatarUrlToSave,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      String msg = 'Gagal simpan: $e';
      if (e.toString().toLowerCase().contains('duplicate') ||
          e.toString().toLowerCase().contains('unique')) {
        msg = 'Username sudah dipakai. Coba yang lain.';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _location.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPicked = _pickedBytes != null;
    final hasAvatar = hasPicked || (_currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          titleSpacing: 12,
          title: _glass(
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.edit_rounded, size: 18, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/wp_chat_screen.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(color: const Color(0xFF06121A).withOpacity(0.78)),
            ),
            SafeArea(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(14, 68, 14, 14),
                      children: [
                        _glass(
                          radius: 22,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Center(
                                  child: Stack(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.18),
                                            width: 2,
                                          ),
                                        ),
                                        child: CircleAvatar(
                                          radius: 52,
                                          backgroundColor: Colors.white.withOpacity(0.10),
                                          backgroundImage: hasPicked
                                              ? MemoryImage(_pickedBytes!)
                                              : (hasAvatar && _currentAvatarUrl != null)
                                                  ? NetworkImage(_currentAvatarUrl!)
                                                  : null,
                                          child: !hasAvatar
                                              ? const Icon(Icons.person,
                                                  size: 52, color: Colors.white54)
                                              : null,
                                        ),
                                      ),
                                      Positioned(
                                        right: 2,
                                        bottom: 2,
                                        child: InkWell(
                                          onTap: _pickImage,
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              gradient: _aiGrad,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.add,
                                                size: 18, color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Update your info',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        _glass(
                          radius: 22,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                _Field(label: 'Full Name', controller: _fullName),
                                const SizedBox(height: 12),
                                _Field(label: 'Username', controller: _username),
                                const SizedBox(height: 12),
                                _Field(label: 'Location', controller: _location),
                                const SizedBox(height: 12),
                                _Field(
                                  label: 'Phone',
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: _userGrad,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: TextButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Save',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  const _Field({
    required this.label,
    required this.controller,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.70),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter $label',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.50)),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}