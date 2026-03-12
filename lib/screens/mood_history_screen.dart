import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mind_ease_ui/services/mood_service.dart';

class MoodHistoryScreen extends StatelessWidget {
  const MoodHistoryScreen({super.key});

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

  String formatDate(String isoDate) {
    final date = DateTime.parse(isoDate).toLocal();
    return DateFormat('dd MMM yyyy • HH:mm').format(date);
  }

  String moodEmoji(int mood) {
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

  String moodLabel(int mood) {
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

  @override
  Widget build(BuildContext context) {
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
                  Icon(Icons.history_rounded, size: 18, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Mood History',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/otak_mindEase_2.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(color: const Color(0xFF06121A).withOpacity(0.78)),
            ),
            SafeArea(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: MoodService.getMoodHistory(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: _glass(
                        radius: 20,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Error: ${snapshot.error}',
                            style: TextStyle(color: Colors.white.withOpacity(0.9)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }

                  final moods = snapshot.data ?? [];

                  if (moods.isEmpty) {
                    return Center(
                      child: _glass(
                        radius: 20,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Belum ada data mood 😌\nYuk isi mood pertamamu!',
                            style: TextStyle(color: Colors.white.withOpacity(0.9)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 68, 14, 14),
                    itemCount: moods.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final mood = moods[index];

                      // mood bisa int/num/string tergantung data lama
                      final moodValRaw = mood['mood'];
                      final moodVal = (moodValRaw is int)
                          ? moodValRaw
                          : (moodValRaw is num)
                              ? moodValRaw.toInt()
                              : int.tryParse(moodValRaw.toString()) ?? 0;

                      final note = (mood['note'] ?? '').toString().trim();
                      final createdAt = (mood['created_at'] ?? '').toString();

                      final grad = index.isEven ? _userGrad : _aiGrad;

                      return _glass(
                        radius: 18,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Accent + emoji
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: grad,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.20),
                                      blurRadius: 18,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    moodEmoji(moodVal),
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      moodLabel(moodVal),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      note.isEmpty ? 'Tanpa catatan' : note,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.78),
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.access_time_rounded,
                                          size: 14,
                                          color: Colors.white.withOpacity(0.65),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            createdAt.isEmpty
                                                ? '-'
                                                : formatDate(createdAt),
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.65),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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