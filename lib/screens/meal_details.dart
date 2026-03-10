import 'package:culina_app/providers/meals_provider.dart';
import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:culina_app/providers/favorites_provider.dart';
//import 'package:meals/widgets/meal_item_trait.dart';
//import 'package:meals/widgets/nutrition_circle.dart';
import 'package:culina_app/widgets/nutrition_progress_circle.dart';
import 'package:flutter/services.dart'; //za providan vrh
import 'dart:io';

class MealDetailsScreen extends ConsumerWidget {
  MealDetailsScreen({super.key, required this.meal});

  final Meal meal;
  //final void Function(Meal meal) onToggleFavorite; //i ovde i u meals i u categories

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const dailyGoals = {'kal': 2000, 'proteina': 120, 'u.h.': 250, 'masti': 70};

    final favoriteMeals = ref.watch(favoriteMealsProvider);
    final isFavorite = favoriteMeals.contains(meal);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    final complexityText =
        meal.complexity.name[0].toUpperCase() +
        meal.complexity.name.substring(1);

    final affordabilityText =
        meal.affordability.name[0].toUpperCase() +
        meal.affordability.name.substring(1);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const SizedBox(),
        actions: [
          IconButton(
            onPressed: () {
              final wasAdded = ref
                  .read(favoriteMealsProvider.notifier)
                  .toggleMealFavoriteStatus(meal);
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    wasAdded
                        ? 'Recept je dodat u omiljene.'
                        : 'Recept je uklonjen iz omiljenih.',
                  ),
                ),
              );
            },
            icon: AnimatedSwitcher(
              //za promenu srca + tranzicija
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutBack, // bounce/pop
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: Tween<double>(begin: 0.2, end: 1).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isFavorite),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              ref.read(mealsProvider.notifier).removeMeal(meal.id);
              ref
                  .read(favoriteMealsProvider.notifier)
                  .removeById(meal.id); //ukloni i iz favorites

              Navigator.of(context).popUntil((route) => route.isFirst); //vracam se na pocetnu
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recept je obrisan.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Hero(
            tag: meal.id,
            child: meal.imageUrl.startsWith('http')
                ? Image.network(
                    meal.imageUrl,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Image.file(
                    File(meal.imageUrl),
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
          ),

          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 260),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      //const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 16,
                            color: const Color(
                              0xFF4A3428,
                            ).withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${meal.duration} min',
                            style: TextStyle(
                              color: const Color(
                                0xFF4A3428,
                              ).withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 14),

                          Icon(
                            Icons.work,
                            size: 16,
                            color: const Color(
                              0xFF4A3428,
                            ).withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            complexityText,
                            style: TextStyle(
                              color: const Color(
                                0xFF4A3428,
                              ).withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 10),

                          Icon(
                            Icons.attach_money,
                            size: 16,
                            color: const Color(
                              0xFF4A3428,
                            ).withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            affordabilityText,
                            style: TextStyle(
                              color: const Color(
                                0xFF4A3428,
                              ).withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        meal.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall!
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4A3428),
                            ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        meal.description,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w400,
                          color: const Color.fromARGB(164, 74, 52, 40),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          NutritionProgressCircle(
                            value: meal.calories,
                            goal: dailyGoals['kal']!,
                            label: 'Energija',
                            unit: 'kal',
                          ),
                          NutritionProgressCircle(
                            value: meal.protein,
                            goal: dailyGoals['proteina']!,
                            label: 'Proteina',
                            unit: 'g',
                          ),
                          NutritionProgressCircle(
                            value: meal.carbs,
                            goal: dailyGoals['u.h.']!,
                            label: 'Ugljeni h.',
                            unit: 'g',
                          ),
                          NutritionProgressCircle(
                            value: meal.fat,
                            goal: dailyGoals['masti']!,
                            label: 'Masti',
                            unit: 'g',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Text(
                            'Sastojci:',
                            style: Theme.of(context).textTheme.titleLarge!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF4A3428),
                                ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Divider(
                              thickness: 1,
                              color: const Color(
                                0xFFF1E6D9,
                              ).withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceEvenly,
                        children: [
                          for (final ingredient in meal.ingredients)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFF1E6D9,
                                ).withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                ingredient,
                                style: Theme.of(context).textTheme.bodyMedium!
                                    .copyWith(
                                      color: const Color(0xFF4A3428),
                                      fontSize: 13,
                                    ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      Row(
                        children: [
                          Text(
                            'Koraci:',
                            style: Theme.of(context).textTheme.titleLarge!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF4A3428),
                                ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Divider(
                              thickness: 1,
                              color: const Color(
                                0xFFF1E6D9,
                              ).withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      for (int i = 0; i < meal.steps.length; i++)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF1F2A24,
                            ).withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(
                                0xFF1F2A24,
                              ).withValues(alpha: 0.10),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF7A8F2A,
                                  ).withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      color: const Color(0xFF4A3428),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  meal.steps[i],
                                  style: Theme.of(context).textTheme.bodyMedium!
                                      .copyWith(
                                        color: const Color(0xFF4A3428),
                                        height: 1.5,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
