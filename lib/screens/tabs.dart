import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';
import 'package:culina_app/providers/favorites_provider.dart';
import 'package:culina_app/providers/meals_provider.dart';
import 'package:culina_app/screens/categories.dart';
import 'package:culina_app/screens/filters.dart';
import 'package:culina_app/screens/meals.dart';
import 'package:culina_app/screens/new_meal.dart';
import 'package:culina_app/widgets/main_drawer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:culina_app/providers/filters_provider.dart';
//import 'package:culina_app/widgets/meals_search_delegate.dart';
import 'package:culina_app/screens/meal_planner.dart';

const kInitialFilters = {
  Filter.bezGlutena: false,
  Filter.lactoseFree: false,
  Filter.vegetarijanski: false,
  Filter.posno: false,
};

class TabsScreen extends ConsumerStatefulWidget {
  //PROMENA, da je stateless bilo bi samo consumerwidget
  const TabsScreen({super.key});

  @override
  ConsumerState<TabsScreen> createState() {
    return _TabsScreenState();
  }
}

class _TabsScreenState extends ConsumerState<TabsScreen> {
  // i ovde se menja nije samo state nego consumerstate
  int _selectedPageIndex = 0;

  //final List<Meal> _favoriteMeals = [];
  // void _toggleMealFavoriteStatus(Meal meal) {
  //   final isExisting = _favoriteMeals.contains(meal);
  //   if (isExisting) {
  //     setState(() {
  //       _favoriteMeals.remove(meal);
  //     });
  //     _showInfoMessage('Meal is no longer a favorite.');
  //   } else {
  //     setState(() {
  //       _favoriteMeals.add(meal);
  //     });
  //     _showInfoMessage('Meal is marked as a favorite.');
  //   }
  // }

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });
  }

  Future<void> _openAddMealScreen() async {
    final newMeal = await Navigator.of(
      context,
    ).push<Meal>(MaterialPageRoute(builder: (ctx) => const NewMealScreen()));

    if (newMeal == null) return;

    ref
        .read(mealsProvider.notifier)
        .addMeal(
          newMeal,
        ); //OVDE TEK DODAJEM MEAL, A NE U NEWMEAL, tamo sam stavila pop(meal)

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Recept je dodat!')));
  }

  //treba mi zbog side menija tj drawera
  void _setScreen(String identifier) async {
    Navigator.of(context).pop();
    if (identifier == 'filters') {
      await Navigator.of(context).push<Map<Filter, bool>>(
        MaterialPageRoute(builder: (ctx) => const FiltersScreen()),
      );
    }
    if (identifier == 'new-meal') {
      await _openAddMealScreen();
    }

    if (identifier == 'meal-planner') {
      final meals = ref.read(filteredMealsProvider);

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ctx) => MealPlannerScreen(availableMeals: meals),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableMeals = ref.watch(filteredMealsProvider);

    Widget activePage = CategoriesScreen(availableMeals: availableMeals);
    var activePageTitle = ' ';

    if (_selectedPageIndex == 1) {
      final favoriteMeals = ref.watch(favoriteMealsProvider);
      activePage = MealsScreen(
        meals: favoriteMeals,
        //onToggleFavorite: _toggleMealFavoriteStatus,
      );
      activePageTitle = 'Omiljeni recepti';
    }

    return Scaffold(
      appBar: AppBar(title: Text(activePageTitle)),
      drawer: MainDrawer(onSelectScreen: _setScreen),
      body: activePage,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF283618),
        foregroundColor: Colors.white,
        onPressed: _openAddMealScreen,
        elevation: 5,

        child: const Icon(Icons.add),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex, //da bi se dole hajlajtovalo
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_outlined),
            label: 'Kategorije',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_rounded),
            label: 'Omiljeno',
          ),
        ],
      ),
    );
  }
}
