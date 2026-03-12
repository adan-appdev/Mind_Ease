import 'package:flutter/material.dart';
import '../services/mood_service.dart';

class MoodStreakCard extends StatelessWidget {
  const MoodStreakCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: MoodService.getMoodStreak(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildCard('⏳', 'Loading...');
        }

        if (snapshot.hasError) {
          return _buildCard('⚠️', 'Error');
        }

        final streak = snapshot.data ?? 0;

        return _buildCard(
          '🔥',
          '$streak Day Streak',
          subtitle: 'Keep tracking your mood!',
        );
      },
    );
  }

  Widget _buildCard(String emoji, String title, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
