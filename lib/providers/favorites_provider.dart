//import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:culina_app/models/meal.dart';
import 'dart:async';
import 'package:culina_app/services/local_storage_service.dart';

class FavoriteMealsNotifier extends StateNotifier<List<Meal>> {
  FavoriteMealsNotifier(this._storage) : super([]) {
    _loadFavorites();
  }

  final LocalStorageService _storage;

  Future<void> _loadFavorites() async {
    final data = await _storage.loadJson(LocalStorageService.favoritesFileName);

    if (data == null) return;

    if (data is List) {
      final loaded = data
          .whereType<Map<String, dynamic>>()
          .map((m) => Meal.fromJson(m))
          .toList();

      state = loaded;
    }
  }

  Future<void> _saveFavorites() async {
    final list = state.map((m) => m.toJson()).toList();
    await _storage.saveJson(LocalStorageService.favoritesFileName, list);
  }

  bool toggleMealFavoriteStatus(Meal meal) {
    final mealIsFavorite = state.any((m) => m.id == meal.id); //provera da li je u omiljenim

    if (mealIsFavorite) {
      state = state.where((m) => m.id != meal.id).toList();
      unawaited(_saveFavorites());
      return false;
    } else {
      state = [...state, meal];
      unawaited(_saveFavorites());
      return true;
    }
  } //izvucem sve sto je bilo u prethodnoj, napravim novo i dodam meal
  //posto ne mogu da idem remove, svaki put pravim novu listu pa ovde kazem da ako postoji vec u listi onda samo ga ne returnujem
  
  void removeById(String id) {
    state = state.where((m) => m.id != id).toList();
    unawaited(_saveFavorites());
  }

  bool isFavorite(String id) { //za srce
    return state.any((m) => m.id == id);
  }
}

final favoriteMealsProvider =
    StateNotifierProvider<FavoriteMealsNotifier, List<Meal>>((ref) {
      return FavoriteMealsNotifier(LocalStorageService());
    });
