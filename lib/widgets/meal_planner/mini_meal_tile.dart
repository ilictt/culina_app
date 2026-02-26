import 'dart:io';
import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';

class MiniMealTile extends StatelessWidget {
  const MiniMealTile({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: meal.imageUrl.trim().startsWith('http')
                  ? Image.network(
                      meal.imageUrl.trim(),
                      width: 72,
                      height: 56,
                      fit: BoxFit.cover,
                    )
                  : SizedBox(
                      width: 72,
                      height: 56,
                      child: Image.file(
                        File(
                          meal.imageUrl.trim().startsWith('file://')
                              ? Uri.parse(meal.imageUrl.trim()).toFilePath()
                              : meal.imageUrl.trim(),
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 14, color: Colors.grey[500]),
                      const SizedBox(width: 6),
                      Text(
                        '${meal.duration}m',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
