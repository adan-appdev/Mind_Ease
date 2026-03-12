import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mind_ease_ui/screens/mood_history_screen.dart';
import 'package:mind_ease_ui/screens/mood_tracker_screen.dart';
import 'package:mind_ease_ui/services/mood_service.dart';
import 'package:mind_ease_ui/widgets/glass.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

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

  List<String> _last7DaysLabels() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    return List.generate(7, (i) => DateFormat('E').format(start.add(Duration(days: i))));
  }

  @override
  Widget build(BuildContext context) {
    final labels = _last7DaysLabels();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          titleSpacing: 12,
          title: Glass(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: const Row(
              children: [
                Icon(Icons.bar_chart_rounded, size: 18, color: Colors.white),
                SizedBox(width: 10),
                Text('Insights', style: TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
        body: Stack(
          children: [
            Positioned.fill(child: Image.asset('assets/image/wp_chat_screen.jpg', fit: BoxFit.cover)),
            Positioned.fill(child: Container(color: const Color(0xFF06121A).withOpacity(0.68))),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 68, 14, 16),
                children: [
                  FutureBuilder<int>(
                    future: MoodService.getMoodStreak(),
                    builder: (context, snap) {
                      final streak = snap.data ?? 0;
                      return Glass(
                        radius: 20,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: _aiGrad,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(Icons.local_fire_department_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Mood Streak',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    snap.connectionState == ConnectionState.waiting
                                        ? 'Loading...'
                                        : '$streak day(s) streak • Keep going!',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.72),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: _userGrad,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                snap.connectionState == ConnectionState.waiting ? '...' : '$streak🔥',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Glass(
                    radius: 20,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mood (Last 7 days)',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Setiap bar = mood terbaru per hari (1–5).',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.72),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FutureBuilder<List<int>>(
                          future: MoodService.getWeeklyMoods(),
                          builder: (context, snap) {
                            if (snap.connectionState == ConnectionState.waiting) {
                              return const SizedBox(
                                height: 160,
                                child: Center(
                                  child: CircularProgressIndicator(color: Colors.white),
                                ),
                              );
                            }
                            final moods = snap.data ?? List.filled(7, 0);

                            return SizedBox(
                              height: 190,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(7, (i) {
                                  final mood = moods[i];
                                  final isEmpty = mood == 0;
                                  final barH = isEmpty ? 10.0 : mood * 28.0;
                                  final barGrad = isEmpty ? null : (i.isEven ? _userGrad : _aiGrad);

                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            isEmpty ? '-' : mood.toString(),
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.75),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 250),
                                            height: barH,
                                            decoration: BoxDecoration(
                                              color: isEmpty ? Colors.white.withOpacity(0.12) : null,
                                              gradient: barGrad,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            labels[i],
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.70),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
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
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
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
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const MoodTrackerScreen()));
                            },
                            child: const Text(
                              'Track Mood',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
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
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const MoodHistoryScreen()));
                            },
                            child: const Text(
                              'View History',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}