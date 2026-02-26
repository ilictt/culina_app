import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      // prvi start ili nema fajla -> ostavi default test recepte
      return;
    }

    if (data is List) {
      final loadedMeals = data
          .whereType<Map<String, dynamic>>()
          .map((m) => Meal.fromJson(m))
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

      // NOVO:
  _storage.removeMealFromPlanById(id);
  }
}

final mealsProvider = StateNotifierProvider<MealsNotifier, List<Meal>>((ref) {
  return MealsNotifier(LocalStorageService());
});