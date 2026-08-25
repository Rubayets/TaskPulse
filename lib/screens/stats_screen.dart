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
          const SizedBox(height: 16),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 12,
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
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Today',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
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
          const SizedBox(height: 32),
          const Text('Summary', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _buildStatCard('Total Habits', '$totalHabits', Icons.track_changes, const Color(0xFF81D4A3)),
              _buildStatCard('Completed', '$completedToday', Icons.check_circle, const Color(0xFF74B9FF)),
              _buildStatCard('Pending', '$pendingToday', Icons.pending_actions, const Color(0xFFF997A6)),
              _buildStatCard('Best Streak', '$longestStreak 🔥', Icons.local_fire_department, Colors.orange),
            ],
          ),
          const SizedBox(height: 40), // Padding for the docked FAB
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.15),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withOpacity(0.4), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
