import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';
import 'package:culina_app/screens/meal_details.dart';
import 'package:culina_app/widgets/meal_item.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({
    super.key,
    this.title,
    required this.meals,
    this.onRemoveMeal,
  });

  final String? title;
  final List<Meal> meals;
  final void Function(Meal meal)? onRemoveMeal;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late List<Meal> _displayedMeals;

  @override
  void initState() {
    super.initState();
    //moram lokalnu kopiju da bih mogla da brisem i undo a da ne diram originalnu listu
    _displayedMeals = widget.meals.toList();
  }

  void _selectMeal(BuildContext context, Meal meal) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (ctx) => MealDetailsScreen(meal: meal)));
  }

  void _removeMeal(BuildContext context, Meal meal) {
    final mealIndex = _displayedMeals.indexOf(meal);
    if (mealIndex < 0) return;

    setState(() {
      _displayedMeals.removeAt(mealIndex);
    });

    if (widget.onRemoveMeal != null) {
      widget.onRemoveMeal!(meal);
    }

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Obrok je izbrisan.'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Nazad',
          onPressed: () {
            setState(() {
              _displayedMeals.insert(mealIndex, meal);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Ova lista je prazna.',
            style: Theme.of(context).textTheme.headlineLarge!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Istražite dalje!',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );

    if (_displayedMeals.isNotEmpty) {
      content = ListView.builder(
        itemCount: _displayedMeals.length,
        itemBuilder: (ctx, index) {
          final meal = _displayedMeals[index];

          return Dismissible( //ovo sam koristila za swipe ali i ne moram vise
            key: ValueKey(meal.id),
            direction: DismissDirection.endToStart,
            background: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              padding: const EdgeInsets.only(right: 20),
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (direction) {
              _removeMeal(context, meal);
            },
            child: MealItem(
              meal: meal,
              onSelectMeal: (m) {
                _selectMeal(context, m);
              },
            ),
          );
        },
      );
    }

    if (widget.title == null) {
      return content;
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.title!)),
      body: content,
    );
  }
}
