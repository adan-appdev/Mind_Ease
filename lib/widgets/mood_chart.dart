import 'package:flutter/material.dart';
import '../services/mood_service.dart';

class MoodChart extends StatelessWidget {
  const MoodChart({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<int>>(
      future: MoodService.getWeeklyMoods(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final moods = snapshot.data ?? List.filled(7, 0);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: moods.map((mood) {
              final h = (mood == 0) ? 6.0 : mood * 20.0;
              final c = (mood == 0) ? Colors.grey.withOpacity(0.5) : Colors.blueAccent;

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 20,
                    height: h,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(mood == 0 ? '-' : mood.toString(),
                      style: const TextStyle(fontSize: 12)),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}