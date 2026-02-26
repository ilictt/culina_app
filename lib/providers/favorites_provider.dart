//import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:culina_app/models/meal.dart';

class FavoriteMealsNotifier extends StateNotifier<List<Meal>> {
  //ne mogu da editujem existing value in memory, zbog statenotifier klase, uvek moram da kreiras novu, znaci nema ADD I REMOVE

  FavoriteMealsNotifier() : super([]);
  bool toggleMealFavoriteStatus(Meal meal) {
    final mealIsFavorite = state.contains(meal);
    if (mealIsFavorite) {
      //remove
      state = state
          .where((m) => m.id != meal.id)
          .toList(); //posto ne mogu da idem remove, svaki put pravim novu listu pa ovde kazem da ako postoji vec u listi onda samo ga ne returnujem
      return false;
    } else {
      state = [...state, meal];
      return true;
    } //izvucem sve sto je bilo u prethodnoj, napravim novo i dodam meal
  }

  void removeById(String id) {
    state = state.where((m) => m.id != id).toList();
  }

  bool isFavorite(String id) {
    return state.any((m) => m.id == id);
  }
}

final favoriteMealsProvider =
    StateNotifierProvider<FavoriteMealsNotifier, List<Meal>>((ref) {
      return FavoriteMealsNotifier();
    });
