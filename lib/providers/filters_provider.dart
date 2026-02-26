import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:culina_app/providers/meals_provider.dart';

enum Filter { bezGlutena, lactoseFree, vegetarijanski, posno }

class FiltersNotifier extends StateNotifier<Map<Filter, bool>> {
  FiltersNotifier()
    : super({
        Filter.bezGlutena: false,
        Filter.lactoseFree: false,
        Filter.vegetarijanski: false,
        Filter.posno: false,
      });

  void setFilters(Map<Filter, bool> chosenFilters) { //samo mi za reset treba
    state = chosenFilters;
  }

  void setFilter(Filter filter, bool isActive) { //svaki put kad dodam novi filter, idem novo stanje ispočetka
    state = {...state, filter: isActive};
  }
}

final filtersProvider =
    StateNotifierProvider<FiltersNotifier, Map<Filter, bool>>(
      (ref) {
        return FiltersNotifier();
      },
    ); //cuva filtere koji su ukljuceni

final filteredMealsProvider = Provider((ref) { //OVAJ PROVAJDER ZAVISI OD MEALSPROVIDERA I FILTERSPROVIDERA
  final meals = ref.watch(mealsProvider);
  final activeFilters = ref.watch(filtersProvider);

  return meals.where((meal) {
    if (activeFilters[Filter.bezGlutena]! && !meal.bezGlutena) { //ako sam ukljucila filter bez glutena a obrok mi nije bez glutena onda izbaci obrok
      return false;
    }
    if (activeFilters[Filter.lactoseFree]! && !meal.bezLaktoze) {
      return false;
    }
    if (activeFilters[Filter.vegetarijanski]! && !meal.vegetarijanski) {
      return false;
    }
    if (activeFilters[Filter.posno]! && !meal.posno) {
      return false;
    }
    return true;
  }).toList();
});
