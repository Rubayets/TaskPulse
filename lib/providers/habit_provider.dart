import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/storage_service.dart';

class HabitProvider with ChangeNotifier {
  List<Habit> _habits = [];
  final StorageService _storageService = StorageService();

  List<Habit> get habits => _habits;

  Future<void> loadHabits() async {
    _habits = await _storageService.loadHabits();
    _checkResets();
    notifyListeners();
  }

  void _checkResets() {
    final now = DateTime.now();
    bool changed = false;
    for (var habit in _habits) {
      if (habit.lastCompletedDate != null) {
        final last = habit.lastCompletedDate!;
        // Simple daily reset logic
        if (now.difference(last).inDays > 0 || now.day != last.day) {
          if (habit.currentCount < habit.targetCount) {
             habit.streak = 0; // Lost streak
          }
          habit.currentCount = 0;
          changed = true;
        }
      }
    }
    if (changed) {
      _save();
    }
  }

  void addHabit(Habit habit) {
    _habits.add(habit);
    _save();
    notifyListeners();
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      _save();
      notifyListeners();
    }
  }

  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    _save();
    notifyListeners();
  }

  void clearAllHabits() {
    _habits.clear();
    _save();
    notifyListeners();
  }

  void incrementHabit(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      final habit = _habits[index];
      if (habit.currentCount < habit.targetCount) {
        habit.currentCount++;
        habit.lastCompletedDate = DateTime.now();
        
        // Track completion in history for the heatmap
        final dateKey = DateTime.now().toIso8601String().substring(0, 10);
        habit.history[dateKey] = (habit.history[dateKey] ?? 0) + 1;

        if (habit.currentCount == habit.targetCount) {
          habit.streak++;
        }
        _save();
        notifyListeners();
      }
    }
  }

  // Aggregates all habit histories into a single dataset for the HeatMap
  Map<DateTime, int> get heatmapDataset {
    final Map<DateTime, int> dataset = {};
    for (var habit in _habits) {
      habit.history.forEach((dateString, count) {
        final date = DateTime.parse(dateString);
        final normalizedDate = DateTime(date.year, date.month, date.day);
        dataset[normalizedDate] = (dataset[normalizedDate] ?? 0) + count;
      });
    }
    return dataset;
  }

  // Helper method to inject 60 days of random historical data for visualization
  void injectDummyData() {
    final random = math.Random();
    final now = DateTime.now();

    final fakeHabits = [
      Habit(title: 'Morning Yoga', description: '15 min stretch', targetCount: 1, frequency: 'daily'),
      Habit(title: 'Read a Book', description: 'At least 10 pages', targetCount: 1, frequency: 'daily'),
      Habit(title: 'Hydrate', description: 'Drink 5 glasses of water', targetCount: 5, frequency: 'daily'),
      Habit(title: 'Call Family', description: 'Catch up', targetCount: 1, frequency: 'weekly'),
    ];

    for (var habit in fakeHabits) {
      habit.streak = random.nextInt(15) + 2; // Random current streak
      
      // Populate the last 60 days with random completions
      for (int i = 0; i <= 60; i++) {
        final date = now.subtract(Duration(days: i));
        // 65% chance to have completed the habit on any given day
        if (random.nextDouble() > 0.35) {
          final dateKey = date.toIso8601String().substring(0, 10);
          habit.history[dateKey] = habit.targetCount == 1 
              ? 1 
              : random.nextInt(habit.targetCount) + 1;
        }
      }
    }

    _habits.addAll(fakeHabits);
    _save();
    notifyListeners();
  }

  void _save() {
    _storageService.saveHabits(_habits);
  }
}
