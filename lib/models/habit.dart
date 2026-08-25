import 'dart:convert';
import 'package:uuid/uuid.dart';

class Habit {
  final String id;
  String title;
  String description;
  int targetCount;
  int currentCount;
  String frequency;
  int streak;
  DateTime? lastCompletedDate;
  Map<String, int> history;
  int focusMinutes;

  Habit({
    String? id,
    required this.title,
    this.description = '',
    this.targetCount = 1,
    this.currentCount = 0,
    this.frequency = 'daily',
    this.streak = 0,
    this.lastCompletedDate,
    Map<String, int>? history,
    this.focusMinutes = 25,
  }) : id = id ?? const Uuid().v4(),
       history = history ?? {};

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'targetCount': targetCount,
      'currentCount': currentCount,
      'frequency': frequency,
      'streak': streak,
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      'history': history,
      'focusMinutes': focusMinutes,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      targetCount: map['targetCount']?.toInt() ?? 1,
      currentCount: map['currentCount']?.toInt() ?? 0,
      frequency: map['frequency'] ?? 'daily',
      streak: map['streak']?.toInt() ?? 0,
      lastCompletedDate: map['lastCompletedDate'] != null ? DateTime.parse(map['lastCompletedDate']) : null,
      history: map['history'] != null ? Map<String, int>.from(map['history']) : {},
      focusMinutes: map['focusMinutes']?.toInt() ?? 25,
    );
  }

  String toJson() => json.encode(toMap());

  factory Habit.fromJson(String source) => Habit.fromMap(json.decode(source));
}
