import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mind_ease_ui/auth/LoginScreen.dart';
import 'package:mind_ease_ui/profile/edit_profile_screen.dart';
import 'package:mind_ease_ui/services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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

  late Future<Map<String, dynamic>?> _future;

  @override
  void initState() {
    super.initState();
    _future = ProfileService.getMyProfile();
  }

  void _refresh() {
    setState(() => _future = ProfileService.getMyProfile());
  }

  Future<void> _goEdit() async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (changed == true) _refresh();
  }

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

  static String _shortenId(String id) {
    if (id.length <= 12) return id;
    return '${id.substring(0, 6)}...${id.substring(id.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final email = ProfileService.email;
    final userId = ProfileService.userId;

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
                  Icon(Icons.person_rounded, size: 18, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Profile', style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _glass(
                child: IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.settings),
                  onPressed: _goEdit,
                ),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/paus1.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(color: const Color(0xFF06121A).withOpacity(0.78)),
            ),
            SafeArea(
              child: FutureBuilder<Map<String, dynamic>?>(
                future: _future,
                builder: (context, snap) {
                  final p = snap.data;
                  final fullName = (p?['full_name'] ?? '-').toString();
                  final usernameRaw = (p?['username'] ?? '').toString().trim();
                  final username = usernameRaw.isEmpty ? '-' : '@$usernameRaw';
                  final location = (p?['location'] ?? '-').toString().trim();
                  final phone = (p?['phone'] ?? '-').toString().trim();

                  final avatarUrl = p?['avatar_url']?.toString();
                  final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

                  return ListView(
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
                                        radius: 50,
                                        backgroundColor: Colors.white.withOpacity(0.10),
                                        backgroundImage:
                                            hasAvatar ? NetworkImage(avatarUrl) : null,
                                        child: !hasAvatar
                                            ? const Icon(Icons.person,
                                                size: 50, color: Colors.white54)
                                            : null,
                                      ),
                                    ),
                                    Positioned(
                                      right: 2,
                                      bottom: 2,
                                      child: InkWell(
                                        onTap: _goEdit,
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
                              const SizedBox(height: 12),
                              Text(
                                fullName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                username,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontWeight: FontWeight.w700,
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
                              _InfoRow(label: 'User ID', value: _shortenId(userId)),
                              const SizedBox(height: 12),
                              _InfoRow(label: 'Email Address', value: email),
                              const SizedBox(height: 12),
                              _InfoRow(label: 'Location', value: location.isEmpty ? '-' : location),
                              const SizedBox(height: 12),
                              _InfoRow(label: 'Phone', value: phone.isEmpty ? '-' : phone),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: _userGrad,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: TextButton(
                                onPressed: _goEdit,
                                child: const Text(
                                  'Edit profile',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: _aiGrad,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: TextButton.icon(
                                onPressed: () async {
                                  await ProfileService.logout();
                                  if (!context.mounted) return;

                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                                    (route) => false,
                                  );
                                },
                                icon: const Icon(Icons.logout_rounded,
                                    color: Colors.white, size: 18),
                                label: const Text(
                                  'Logout',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}