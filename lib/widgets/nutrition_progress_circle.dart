import 'package:flutter/material.dart';

class NutritionProgressCircle extends StatelessWidget {
  const NutritionProgressCircle({
    super.key,
    required this.value,
    required this.goal,
    required this.label,
    required this.unit,
  });

  final int value;
  final int goal;
  final String label;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final textColor = const Color(0xFF1F2A24);

    return SizedBox(
      width: 80,
      height: 80,
      child: TweenAnimationBuilder<double>(
        //pocetak sam dodala kao animaciju kod kruga!!!
        tween: Tween<double>(begin: 0, end: (value / goal).clamp(0.0, 1.0)), //da ne predje 100%
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (context, animatedProgress, child) {
          final displayedValue = (animatedProgress * goal).round();
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: animatedProgress,
                  strokeWidth: 5,
                  backgroundColor: const Color(0xFFF3E7D8),
                  color: const Color(0xFF7A8F2A),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$displayedValue $unit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: textColor.withAlpha(102), 
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
