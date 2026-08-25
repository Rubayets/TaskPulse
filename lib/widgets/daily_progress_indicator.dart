import 'package:flutter/material.dart';

class DailyProgressIndicator extends StatelessWidget {
  final int current;
  final int target;
  final Color? color;

  const DailyProgressIndicator({
    super.key,
    required this.current,
    required this.target,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final bool isCompleted = current >= target;
    
    final activeColor = color ?? (isCompleted ? Colors.green : Theme.of(context).colorScheme.primary);
    final bgColor = color != null ? color!.withOpacity(0.3) : Colors.grey.withOpacity(0.2);

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  backgroundColor: bgColor,
                  color: activeColor,
                  strokeWidth: 5,
                );
              },
            ),
          ),
          if (isCompleted)
            Icon(Icons.check, color: activeColor, size: 28)
          else
            Text(
              '$current/$target',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: activeColor,
              ),
            ),
        ],
      ),
    );
  }
}
