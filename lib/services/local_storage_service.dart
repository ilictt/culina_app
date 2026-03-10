import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LocalStorageService {
  static const String mealsFileName = 'meals.json';
  static const String favoritesFileName = 'favorites.json';
  static const String mealPlanFileName = 'meal_plan.json';

  Future<File> _getFile(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  Future<void> saveJson(String fileName, Object data) async {
    final file = await _getFile(fileName); //nadjem documents fajl
    final jsonString = jsonEncode(data); //podatke pretvorim u json string
    await file.writeAsString(jsonString); //upisem te podatke u fajl
  }

  Future<dynamic> loadJson(String fileName) async { //vraca sta god da je u fajlu, lista ili mapa, pa je zato dynamic
    try {
      final file = await _getFile(fileName);
      final exists = await file.exists(); //ako fajl ne postoji (prvi start aplikacije), vraca null
      if (!exists) return null;

      final jsonString = await file.readAsString();
      if (jsonString.trim().isEmpty) return null;

      return jsonDecode(jsonString);
    } catch (_) {
      return null; // ako je fajl ostecen ili json nije validan, vrati null
    }
  }
  
  //kad recept obrisem da ga obrisem i iz plana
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
