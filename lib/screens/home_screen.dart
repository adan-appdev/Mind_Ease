import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mind_ease_ui/profile/profile_screen.dart';
import 'package:mind_ease_ui/screens/MusicScreen.dart';
import 'package:mind_ease_ui/screens/chat_history_screen.dart';
import 'package:mind_ease_ui/screens/chat_screen.dart';
import 'package:mind_ease_ui/screens/insights_screen.dart';
import 'package:mind_ease_ui/screens/mood_history_screen.dart';
import 'package:mind_ease_ui/screens/mood_tracker_screen.dart';
import 'package:mind_ease_ui/services/mood_service.dart';
import 'package:mind_ease_ui/services/profile_service.dart';
import 'package:mind_ease_ui/theme/me_theme.dart';
import 'package:mind_ease_ui/widgets/glass.dart';
import 'package:mind_ease_ui/widgets/wallpaper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService.getMyProfile();
  }

  void _refreshProfile() {
    setState(() {
      _profileFuture = ProfileService.getMyProfile();
    });
  }

  String _name(Map<String, dynamic>? p) {
    final fullName = (p?['full_name'] ?? '').toString().trim();
    if (fullName.isNotEmpty) return fullName;

    final user = Supabase.instance.client.auth.currentUser;
    return user?.userMetadata?['full_name'] ??
        user?.email?.split('@').first ??
        'Friend';
  }

  String _moodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😞';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }

  String _moodLabel(int mood) {
    switch (mood) {
      case 1:
        return 'Lagi berat';
      case 2:
        return 'Kurang oke';
      case 3:
        return 'Netral';
      case 4:
        return 'Lumayan';
      case 5:
        return 'Senang';
      default:
        return 'Mood';
    }
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
    // setelah balik dari Profile/Edit Profile -> refresh avatar di Home
    _refreshProfile();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Wallpaper(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
              children: [
                // ===== Header =====
                FutureBuilder<Map<String, dynamic>?>(
                  future: _profileFuture,
                  builder: (context, snap) {
                    final p = snap.data;
                    final name = _name(p);
                    final avatarUrl = p?['avatar_url']?.toString();

                    return Glass(
                      radius: 22,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          // Avatar (ganti dari paus.jpg)
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: _openProfile,
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.20),
                                    blurRadius: 18,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 23,
                                backgroundColor: Colors.white.withOpacity(0.10),
                                backgroundImage:
                                    (avatarUrl != null && avatarUrl.isNotEmpty)
                                        ? NetworkImage(avatarUrl)
                                        : null,
                                child: (avatarUrl == null || avatarUrl.isEmpty)
                                    ? const Icon(Icons.person_rounded,
                                        color: Colors.white70)
                                    : null,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hi, $name',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Let’s take care of your mind today.',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.72),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 10),

                          _IconGlassButton(
                            tooltip: 'Insights',
                            icon: Icons.bar_chart_rounded,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const InsightsScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 14),

                // ===== Hero: Today mood + Streak + CTA =====
                Glass(
                  radius: 24,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        title: 'Daily Check-in',
                        subtitle: 'Isi mood supaya rekomendasi & insight makin akurat.',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // Today Mood
                          Expanded(
                            child: FutureBuilder<int?>(
                              future: MoodService.getTodayMood(),
                              builder: (context, snap) {
                                final mood = snap.data;
                                return _MiniInfoCard(
                                  gradient: MeTheme.gradPrimary,
                                  iconWidget: Text(
                                    mood == null ? '🙂' : _moodEmoji(mood),
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                  title: mood == null ? 'Belum diisi' : _moodLabel(mood),
                                  subtitle: mood == null
                                      ? 'Isi mood hari ini'
                                      : 'Level $mood/5',
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Streak
                          Expanded(
                            child: FutureBuilder<int>(
                              future: MoodService.getMoodStreak(),
                              builder: (context, snap) {
                                final streak = snap.data ?? 0;
                                final subtitle = snap.connectionState ==
                                        ConnectionState.waiting
                                    ? 'Loading...'
                                    : '$streak hari';

                                return _MiniInfoCard(
                                  gradient: MeTheme.gradSecondary,
                                  icon: Icons.local_fire_department_rounded,
                                  title: 'Streak',
                                  subtitle: subtitle,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _GradientButton(
                              gradient: MeTheme.gradPrimary,
                              label: 'Track Mood',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MoodTrackerScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GradientButton(
                              gradient: MeTheme.gradSecondary,
                              label: 'Chat AI',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ChatScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ===== Quick Actions =====
                Glass(
                  radius: 24,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        title: 'Quick Actions',
                        subtitle: 'Akses cepat fitur MindEase.',
                      ),
                      const SizedBox(height: 12),
                      GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.20,
                        ),
                        children: [
                          _QuickCard(
                            title: 'Chat',
                            subtitle: 'Curhat sekarang',
                            icon: Icons.chat_bubble_rounded,
                            gradient: MeTheme.gradSecondary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ChatScreen(),
                                ),
                              );
                            },
                          ),
                          _QuickCard(
                            title: 'Music',
                            subtitle: 'Relax & focus',
                            icon: Icons.music_note_rounded,
                            gradient: MeTheme.gradPrimary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MusicScreen(),
                                ),
                              );
                            },
                          ),
                          _QuickCard(
                            title: 'Mood History',
                            subtitle: 'Lihat catatan',
                            icon: Icons.history_rounded,
                            gradient: MeTheme.gradSecondary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MoodHistoryScreen(),
                                ),
                              );
                            },
                          ),
                          _QuickCard(
                            title: 'Chat History',
                            subtitle: 'Session chat',
                            icon: Icons.schedule_rounded,
                            gradient: MeTheme.gradPrimary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ChatHistoryScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ===== Weekly mini chart =====
                Glass(
                  radius: 24,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        title: 'Weekly Mood',
                        subtitle: 'Mood terbaru tiap hari (7 hari terakhir).',
                      ),
                      const SizedBox(height: 12),
                      FutureBuilder<List<int>>(
                        future: MoodService.getWeeklyMoods(),
                        builder: (context, snap) {
                          if (snap.connectionState ==
                              ConnectionState.waiting) {
                            return const SizedBox(
                              height: 90,
                              child: Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white),
                              ),
                            );
                          }
                          final moods = snap.data ?? List.filled(7, 0);

                          return SizedBox(
                            height: 92,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(7, (i) {
                                final mood = moods[i];
                                final isEmpty = mood == 0;
                                final h = isEmpty ? 10.0 : (mood * 16.0);
                                final grad = (i.isEven)
                                    ? MeTheme.gradPrimary
                                    : MeTheme.gradSecondary;

                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                          height: h,
                                          decoration: BoxDecoration(
                                            color: isEmpty
                                                ? Colors.white.withOpacity(0.12)
                                                : null,
                                            gradient: isEmpty ? null : grad,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          isEmpty ? '-' : mood.toString(),
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.70),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ====== Small UI components ======

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withOpacity(0.72),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _IconGlassButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _IconGlassButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 16,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white.withOpacity(0.9)),
        onPressed: onTap,
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final LinearGradient gradient;
  final String label;
  final VoidCallback onTap;

  const _GradientButton({
    required this.gradient,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextButton(
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  final LinearGradient gradient;
  final IconData? icon;
  final Widget? iconWidget;
  final String title;
  final String subtitle;

  const _MiniInfoCard({
    required this.gradient,
    this.icon,
    this.iconWidget,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: iconWidget ?? Icon(icon, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.70),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _QuickCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.70),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white.withOpacity(0.70)),
          ],
        ),
      ),
    );
  }
}