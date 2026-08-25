import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import '../providers/habit_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final habitProvider = Provider.of<HabitProvider>(context);
    final habits = habitProvider.habits;

    final totalHabits = habits.length;
    final completedToday = habits.where((h) => h.currentCount >= h.targetCount).length;
    final pendingToday = totalHabits - completedToday;

    int longestStreak = 0;
    for (var habit in habits) {
      if (habit.streak > longestStreak) {
        longestStreak = habit.streak;
      }
    }

    final progress = totalHabits == 0 ? 0.0 : (completedToday / totalHabits);
    final dataset = habitProvider.heatmapDataset;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        color: const Color(0xFFF76B7C), // Pink theme color
                        strokeCap: StrokeCap.round,
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Today',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Completion Density', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Card(
            color: Colors.white.withOpacity(0.05),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: HeatMapCalendar(
                datasets: dataset,
                colorMode: ColorMode.opacity,
                colorsets: const {
                  1: Color(0xFFF76B7C), // Uses the vibrant pink based on density
                },
                defaultColor: Colors.white.withOpacity(0.1),
                textColor: Colors.white,
                onClick: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Completions on ${value.toString().substring(0,10)}: ${dataset[value] ?? 0}')),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Summary', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.6, // Short rectangular blocks
            children: [
              _buildCompactStatCard('Total', '$totalHabits', Icons.track_changes, const Color(0xFF81D4A3)),
              _buildCompactStatCard('Completed', '$completedToday', Icons.check_circle, const Color(0xFF74B9FF)),
              _buildCompactStatCard('Pending', '$pendingToday', Icons.pending_actions, const Color(0xFFF997A6)),
              _buildCompactStatCard('Best Streak', '$longestStreak 🔥', Icons.local_fire_department, Colors.orange),
            ],
          ),
          const SizedBox(height: 40), // Padding for the docked FAB
        ],
      ),
    );
  }

  Widget _buildCompactStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
