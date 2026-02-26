import 'package:flutter_riverpod/legacy.dart';
import 'package:culina_app/data/test_recepti.dart';
import 'package:culina_app/models/meal.dart';

class MealsNotifier extends StateNotifier<List<Meal>> { //notifier klasa upravlja listom obroka
  MealsNotifier() : super(mealsList); 

  void addMeal(Meal meal) {
    state = [meal, ...state];
  }
  void removeMeal(String id) {
  state = state.where((meal) => meal.id != id).toList();
}
}

final mealsProvider = StateNotifierProvider<MealsNotifier, List<Meal>>((ref) {
  return MealsNotifier();
});
