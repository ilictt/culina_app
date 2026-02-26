import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';
import 'package:culina_app/screens/meal_details.dart';

class MealsSearchDelegate extends SearchDelegate<Meal?> {
  MealsSearchDelegate(this.meals);

  final List<Meal> meals;

  List<Meal> _filterMeals(String q) { //poenta mi je da bilo u nazivu, sastojcima ili u opisu bude trazena rec
    final queryLower = q.trim().toLowerCase();
    if (queryLower.isEmpty) return meals;

    return meals.where((meal) {
      final inTitle = meal.title.toLowerCase().contains(queryLower);
      final inDescription = meal.description.toLowerCase().contains(queryLower);
      final inIngredients = meal.ingredients.any(
        (text) => text.toLowerCase().contains(queryLower),
      );

      return inTitle || inDescription || inIngredients;
    }).toList();
  }

  @override
  List<Widget>? buildActions(BuildContext context) { //brisanje
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) { //back
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) { //sta se prikazuje
    final results = _filterMeals(query);

    if (results.isEmpty) {
      return const Center(child: Text('No meals found.'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (ctx, index) {
        final meal = results[index];
        return ListTile(
          title: Text(meal.title),
          subtitle: Text(
            meal.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            close(context, meal);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MealDetailsScreen(meal: meal),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }
}
