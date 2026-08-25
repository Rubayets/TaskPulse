import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import 'streak_badge.dart';
import 'daily_progress_indicator.dart';
import '../screens/add_edit_habit_screen.dart';
import '../screens/focus_timer_screen.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;

  static const List<Color> _cardColors = [
    Color(0xFF81D4A3), // Pastel green
    Color(0xFFF76B7C), // Pinkish red
    Color(0xFFF997A6), // Light pink
  ];

  const HabitCard({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitProvider>(context, listen: false);
    final isCompleted = habit.currentCount >= habit.targetCount;
    
    // Pick a consistent vibrant color based on ID
    final cardColor = _cardColors[habit.id.hashCode.abs() % _cardColors.length];
    const textColor = Colors.white;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 6,
      shadowColor: cardColor.withOpacity(0.5),
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Open edit screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditHabitScreen(habit: habit),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              DailyProgressIndicator(
                current: habit.currentCount,
                target: habit.targetCount,
                color: textColor,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      habit.frequency == 'daily' ? 'every day' : 'every week',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textColor.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              StreakBadge(streak: habit.streak),
              // Show a Timer button if not completed
              if (!isCompleted)
                IconButton(
                  icon: const Icon(Icons.timer_outlined),
                  iconSize: 26,
                  color: textColor,
                  tooltip: 'Start Focus Timer',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FocusTimerScreen(habit: habit),
                      ),
                    );
                  },
                ),
              // Show the Quick Add / Done button
              IconButton(
                icon: Icon(isCompleted ? Icons.check_circle : Icons.add_circle_outline),
                iconSize: 26,
                color: textColor,
                tooltip: 'Quick Log',
                onPressed: isCompleted
                    ? null
                    : () {
                        provider.incrementHabit(habit.id);
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
