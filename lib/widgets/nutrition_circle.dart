import 'package:flutter/material.dart';

class NutritionCircle extends StatelessWidget {
  const NutritionCircle({
    super.key,
    required this.value,
    required this.label,
    required this.unit,
  });

  final int value;
  final String label;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final textColor = const Color(0xFF4A3428);

    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE9D7C3).withValues(alpha: 0.55),
          width: 2,
        ),
        color: Colors.white,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$value $unit',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),

            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: textColor.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
