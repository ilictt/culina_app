import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

// jednostavan servis za cuvanje/ucitavanje podataka lokalno (u fajl).
class LocalStorageService {
  static const String mealsFileName = 'meals.json';
  static const String favoritesFileName = 'favorites.json';
  static const String mealPlanFileName = 'meal_plan.json';

  Future<File> _getFile(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  Future<void> saveJson(String fileName, Object data) async {
    final file = await _getFile(fileName);
    final jsonString = jsonEncode(data);
    await file.writeAsString(jsonString);
  }

  /// Ucitaj JSON iz fajla. Ako fajl ne postoji (prvi start aplikacije), vraca null.
  Future<dynamic> loadJson(String fileName) async {
    try {
      final file = await _getFile(fileName);
      final exists = await file.exists();
      if (!exists) return null;

      final jsonString = await file.readAsString();
      if (jsonString.trim().isEmpty) return null;

      return jsonDecode(jsonString);
    } catch (_) {
      // Ako je fajl ostecen ili json nije validan, radije vrati null
      // (aplikacija ce koristiti default podatke).
      return null;
    }
  }

  /// Opcionalno: obrisati fajl (npr. za "reset" podataka).
  Future<void> deleteFile(String fileName) async {
    final file = await _getFile(fileName);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Uklanja obrok iz celog meal plana po id-u.
  /// Koristi se kad se recept obrise iz aplikacije.
  Future<void> removeMealFromPlanById(String mealId) async {
    final data = await loadJson(mealPlanFileName);
    if (data == null || data is! Map) return;

    bool changed = false;

    data.forEach((dateKey, dayMap) {
      if (dayMap is! Map) return;

      dayMap.forEach((slotName, mealsList) {
        if (mealsList is List) {
          mealsList.removeWhere((mealJson) {
            if (mealJson is Map<String, dynamic>) {
              final id = mealJson['id'];
              if (id == mealId) {
                changed = true;
                return true;
              }
            }
            return false;
          });
        }
      });
    });

    if (changed) {
      await saveJson(mealPlanFileName, data);
    }
  }
}
