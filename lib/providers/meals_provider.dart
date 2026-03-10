import 'dart:async';

//import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:culina_app/data/test_meals.dart';
import 'package:culina_app/models/meal.dart';
import 'package:culina_app/services/local_storage_service.dart';

class MealsNotifier extends StateNotifier<List<Meal>> {
  MealsNotifier(this._storage) : super(mealsList) {
    _loadMeals(); // kad se provider napravi, probaj da ucitas sacuvane podatke
  }

  final LocalStorageService _storage;

  Future<void> _loadMeals() async {
    final data = await _storage.loadJson(LocalStorageService.mealsFileName);

    if (data == null) {
      return;       // prvi start ili nema fajla onda test recepti
    }

    if (data is List) { //konvertovanje JSON u Meal objekte
      final loadedMeals = data
          .whereType<Map<String, dynamic>>() //da uzmem samo elemente koji izgledaju kao json objekat
          .map((m) => Meal.fromJson(m)) //svaki json objekat pretvaram u meal
          .toList();

      if (loadedMeals.isNotEmpty) {
        state = loadedMeals;
      }
    }
  }

  Future<void> _saveMeals() async {
    final list = state.map((m) => m.toJson()).toList();
    await _storage.saveJson(LocalStorageService.mealsFileName, list);
  }

  void addMeal(Meal meal) {
    state = [meal, ...state];
    unawaited(_saveMeals());
  }

  void removeMeal(String id) {
    state = state.where((meal) => meal.id != id).toList();
    unawaited(_saveMeals());
  _storage.removeMealFromPlanById(id); //moramda brisem i iz planera
  }
}

final mealsProvider = StateNotifierProvider<MealsNotifier, List<Meal>>((ref) {
  return MealsNotifier(LocalStorageService());
});