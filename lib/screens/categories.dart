import 'package:flutter/material.dart';
import 'package:culina_app/data/test_meals.dart';
import 'package:culina_app/models/category.dart';
import 'package:culina_app/models/meal.dart';
import 'package:culina_app/screens/meal_details.dart';
import 'package:culina_app/screens/meals.dart';
import 'package:culina_app/widgets/category_grid_item.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:culina_app/widgets/meals_search_delegate.dart';
import 'package:culina_app/widgets/today_suggestions.dart';
import '../main.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.availableMeals,
  }); //ovi recepti su vec filtrirani u tabsscreenu preko provajdera

  final List<Meal> availableMeals;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  void _selectCategory(BuildContext context, Category category) {
    final filteredMeals = widget.availableMeals
        .where((meal) => meal.categories.contains(category.id))
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) =>
            MealsScreen(title: category.title, meals: filteredMeals),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryTitleById = {
      //za predloge moram, da bi po id dobio naziv
      for (final c in availableCategories) c.id: c.title,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Pronađite i pripremite',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'omiljene recepte!',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      color: textBrown(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                showSearch(
                  context: context,
                  delegate: MealsSearchDelegate(widget.availableMeals),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  border: Border.all(
                    color: const Color(0xFFEEDCE3).withValues(alpha: 0.8),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 20,
                      color: Color(0xFF4A3428),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pretražite recepte, sastojke...',
                        style: TextStyle(
                          color: const Color(
                            0xFF4A3428,
                          ).withValues(alpha: 0.45),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFF283618),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            TodaySuggestions(
              meals: widget.availableMeals,
              categoryTitleById: categoryTitleById,
              onMealTap: (meal) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => MealDetailsScreen(meal: meal),
                  ),
                );
              },
            ),
            const SizedBox(height: 28),
            Text(
              'Izaberite kategoriju:',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            MasonryGridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              itemCount: availableCategories.length,
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(), //da grid ne skroluje sam nego ceo ekran
              itemBuilder: (ctx, index) {
                final category = availableCategories[index];
                return CategoryGridItem(
                  category: category,
                  height: 90,
                  onSelectCategory: () {
                    _selectCategory(context, category);
                  },
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
