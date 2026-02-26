import 'dart:io';
import 'package:culina_app/main.dart';
import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';



class TodaySuggestions extends StatelessWidget {
  const TodaySuggestions({
    super.key,
    required this.meals,
    required this.categoryTitleById,
    required this.onMealTap,
  });

  final List<Meal> meals;
  final Map<String, String> categoryTitleById;
  final void Function(Meal meal) onMealTap;

  List<Meal> _randomMeals(List<Meal> meals) {
    final shuffledMeals = List<Meal>.from(meals);
    shuffledMeals.shuffle(); //da bi mi izmesao kategorije

    final picked = <Meal>[];
    final usedCategories = <String>{};

    for (final m in shuffledMeals) {
      final firstCat = m.categories.isNotEmpty ? m.categories.first : null;
      if (firstCat == null) continue;

      if (!usedCategories.contains(firstCat)) {
        picked.add(m);
        usedCategories.add(firstCat);
      }
      if (picked.length == 3) break;
    }

    return picked;
  }
  
  @override
  Widget build(BuildContext context) {
    final picks = _randomMeals(meals);

    if (picks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Predlozi dana:',
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.w800,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors
                      .white // u dark modu
                : null,
                
          ),
        ),
        const SizedBox(height: 10),


        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            itemCount: picks.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 12), //tako automatski radi separated gore
            itemBuilder: (ctx, i) {
              final meal = picks[i];

              return _TodayMealCard(meal: meal, onTap: () => onMealTap(meal));
            },
          ),
        ),
      ],
    );
  }
}

class _TodayMealCard extends StatelessWidget {
  const _TodayMealCard({required this.meal, required this.onTap});

  final Meal meal;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    final border = BorderRadius.circular(20);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = textBrown(context);

    Widget imageWidget;
    if (meal.imageUrl.startsWith('http')) {
      imageWidget = Image.network(meal.imageUrl, fit: BoxFit.cover);
    } else {
      imageWidget = Image.file(File(meal.imageUrl), fit: BoxFit.cover);
    }

    return InkWell(
      borderRadius: border,
      onTap: onTap,
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFF7F962B).withValues(alpha: 0.10),
          borderRadius: border,
          border: Border.all(
            color: const Color(0xFF1F2A24).withValues(alpha: 0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // slika
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: border.topLeft,
                topRight: border.topRight,
              ),
              child: SizedBox(
                height: 92,
                width: double.infinity,
                child: imageWidget,
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.title,
                    maxLines: 2,
                    overflow: TextOverflow
                        .ellipsis, //da mi doda ... na kraju ako je naziv duzi od 2 reda
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: t,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: t.withValues(alpha: 0.65),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${meal.duration} min',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
