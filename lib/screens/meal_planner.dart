import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';
import 'dart:io';
//import 'package:culina_app/widgets/meal_planner/mini_meal_tile.dart';
import 'package:culina_app/widgets/meal_planner/meal_slot_section.dart';
import 'package:culina_app/widgets/meal_planner/meal_slot.dart';
import 'package:culina_app/widgets/meal_planner/week_strip.dart';
import 'dart:async';
import 'package:culina_app/services/local_storage_service.dart';

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key, required this.availableMeals});
  final List<Meal> availableMeals;

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  final LocalStorageService _storage = LocalStorageService();
  final Map<String, Map<MealSlot, List<Meal>>> _plan =
      {}; //nacin da cuvam plan obroka po danima, string mi je kljuc i to je datum, vrednost mi je mapa meal slot -dorucak i lista jela

  DateTime _selectedDate = DateTime.now();
  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _savePlan() async {
    final out = <String, dynamic>{};    // pretvaram _plan u JSONmapu (kljuc je string), jer _plan mapa koristi MealSlot kao kljuc, a JSON može da ima samo string kljuceve

    _plan.forEach((dateKey, dayMap) {
      final dayOut = <String, dynamic>{};

      for (final slot in MealSlot.values) {
        final meals = dayMap[slot] ?? []; //vraca vrednost koja je lista obroka za kljuc slot
        dayOut[slot.name] = meals.map((m) => m.toJson()).toList();
      }

      out[dateKey] = dayOut;
    });

    await _storage.saveJson(LocalStorageService.mealPlanFileName, out);
  }

  Future<void> _loadPlan() async {
    final data = await _storage.loadJson(LocalStorageService.mealPlanFileName);
    if (data == null) return;

    if (data is! Map) return;

    final loaded = <String, Map<MealSlot, List<Meal>>>{};

    data.forEach((dateKey, value) {
      if (value is! Map) return;

      final day = <MealSlot, List<Meal>>{
        MealSlot.breakfast: [],
        MealSlot.lunch: [],
        MealSlot.dinner: [],
      };

      value.forEach((slotName, mealsJson) {
        final slot = MealSlot.values.firstWhere(
          (s) => s.name == slotName,
          orElse: () => MealSlot.breakfast, //da ne pukne
        );

        if (mealsJson is List) {
          day[slot] = mealsJson
              .whereType<Map<String, dynamic>>()
              .map((m) => Meal.fromJson(m))
              .toList();
        }
      });

      loaded[dateKey.toString()] = day;
    });

    setState(() {
      _plan.clear();
      _plan.addAll(loaded);
    });
  }
  String _dateKey(DateTime d) {
    //pretvaranje u kljuc
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Map<MealSlot, List<Meal>> _getDayMap(String key) {
    return _plan.putIfAbsent(
      //bitan koncept, ako datum ne postoji u planu, napravim
      key,
      () => {MealSlot.breakfast: [], MealSlot.lunch: [], MealSlot.dinner: []},
    );
  }

  void _addMealToSlot(MealSlot slot, Meal meal) {
    final key = _dateKey(_selectedDate);
    final day = _getDayMap(key);
    setState(() {
      day[slot]!.add(meal);
    });
    unawaited(_savePlan());
  }

  void _removeMealFromSlot(MealSlot slot, Meal meal) {
    final key = _dateKey(_selectedDate);
    final day = _getDayMap(key);
    final index = day[slot]!.indexOf(meal);
    if (index < 0) return;

    setState(() {
      day[slot]!.removeAt(index);
    });
       unawaited(_savePlan());

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Obrok je uklonjen iz plana.'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Nazad',
          onPressed: () {
            setState(() {
              day[slot]!.insert(index, meal);
            });
            unawaited(_savePlan());
          },
        ),
      ),
    );
  }

  Future<void> _openAddMealSheet(MealSlot slot) async {
    final picked = await showModalBottomSheet<Meal>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              SizedBox(
                height: 360,
                child: ListView.builder(
                  itemCount: widget.availableMeals.length,
                  itemBuilder: (c, i) {
                    final meal = widget.availableMeals[i];
                    return ListTile(
                      leading: meal.imageUrl.trim().isEmpty
                          ? const SizedBox(width: 52, height: 52)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: meal.imageUrl.trim().startsWith('http')
                                    ? Image.network(
                                        meal.imageUrl.trim(),
                                        fit: BoxFit.cover,
                                      )
                                    : Image.file(
                                        File(
                                          meal.imageUrl.trim().startsWith(
                                                'file://',
                                              )
                                              ? Uri.parse(
                                                  meal.imageUrl.trim(),
                                                ).toFilePath()
                                              : meal.imageUrl.trim(),
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),

                      title: Text(
                        meal.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${meal.duration} min • ${meal.complexity.name}',
                      ),
                      onTap: () => Navigator.of(ctx).pop(meal),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      _addMealToSlot(slot, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = _dateKey(_selectedDate);
    final day = _getDayMap(key);

    return Scaffold(
      appBar: AppBar(title: const Text('Plan obroka')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            WeekStrip(
              selectedDate: _selectedDate,
              onDateSelected: (date) {
                setState(() {
                  _selectedDate = date;
                });
              },
            ),
            const SizedBox(height: 6),

            MealSlotSection(
              slot: MealSlot.breakfast,
              items: day[MealSlot.breakfast]!,
              dismissKeyPrefix: key,
              onAdd: () => _openAddMealSheet(MealSlot.breakfast),
              onRemove: (meal) => _removeMealFromSlot(MealSlot.breakfast, meal),
            ),

            MealSlotSection(
              slot: MealSlot.lunch,
              items: day[MealSlot.lunch]!,
              dismissKeyPrefix: key,
              onAdd: () => _openAddMealSheet(MealSlot.lunch),
              onRemove: (meal) => _removeMealFromSlot(MealSlot.lunch, meal),
            ),

            MealSlotSection(
              slot: MealSlot.dinner,
              items: day[MealSlot.dinner]!,
              dismissKeyPrefix: key,
              onAdd: () => _openAddMealSheet(MealSlot.dinner),
              onRemove: (meal) => _removeMealFromSlot(MealSlot.dinner, meal),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
