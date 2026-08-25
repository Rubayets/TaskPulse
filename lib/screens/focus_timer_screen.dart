import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';

class FocusTimerScreen extends StatefulWidget {
  final Habit habit;

  const FocusTimerScreen({super.key, required this.habit});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  late int _totalSeconds;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.habit.focusMinutes * 60;
    _remainingSeconds = _totalSeconds;
  }

  void _startTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        _completeSession();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _completeSession() async {
    Provider.of<HabitProvider>(context, listen: false).incrementHabit(widget.habit.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Focus complete! "${widget.habit.title}" logged.'),
        backgroundColor: Colors.green,
      ),
    );
    
    // Tiny delay allows the flutter pointer/inkwell animations to resolve 
    // before destroying the screen, preventing the mouse_tracker assertion crash.
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSeconds == 0 ? 0.0 : 1 - (_remainingSeconds / _totalSeconds);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2B193D), Color(0xFF9E2A54)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 36),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const Spacer(),
              Text(
                'Focus: ${widget.habit.title}',
                style: const TextStyle(color: Colors.white70, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 48),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      color: const Color(0xFFF76B7C),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Text(
                    _formattedTime,
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 64),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh),
                    color: Colors.white70,
                    iconSize: 36,
                    tooltip: 'Reset',
                  ),
                  const SizedBox(width: 32),
                  FloatingActionButton(
                    heroTag: 'timer_fab',
                    backgroundColor: const Color(0xFFF76B7C),
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shape: const CircleBorder(),
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    child: Icon(_isRunning ? Icons.pause : Icons.play_arrow, size: 36),
                  ),
                  const SizedBox(width: 32),
                  IconButton(
                    onPressed: () {
                      // Fast-forward / Skip for immediate testing/logging
                      _pauseTimer();
                      _completeSession();
                    },
                    icon: const Icon(Icons.fast_forward),
                    color: Colors.white70,
                    iconSize: 36,
                    tooltip: 'Finish Early',
                  ),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'Stay focused for ${widget.habit.focusMinutes} minutes. Progress will automatically log when the timer finishes!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, height: 1.5),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
