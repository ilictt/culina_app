import 'package:flutter/material.dart';
import 'package:culina_app/models/meal.dart';
import 'package:culina_app/widgets/meal_planner/mini_meal_tile.dart';
import 'package:culina_app/widgets/meal_planner/meal_slot.dart';

class MealSlotSection extends StatelessWidget {
  const MealSlotSection({
    super.key,
    required this.slot,
    required this.items,
    required this.onAdd,
    required this.onRemove,
    required this.dismissKeyPrefix,
  });

  final MealSlot slot;
  final List<Meal> items;

  final void Function() onAdd;
  final void Function(Meal meal) onRemove;

  // da Dismissible key bude unikatan po danu/slotu
  final String dismissKeyPrefix;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(slotIcon(slot), size: 26, color: const Color(0xFF4A3428)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  slotLabel(slot),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4A3428),
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onAdd,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFF283618),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Dodajte obrok za ovaj dan',
              style: TextStyle(color: Colors.grey[500]),
            ),
          )
        else
          Column(
            children: items.map((meal) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Dismissible(
                  key: ValueKey('${dismissKeyPrefix}-${slot.name}-${meal.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    padding: const EdgeInsets.only(right: 20),
                    alignment: Alignment
                        .centerRight, //jer mi je kantica bila na sredini bez ovog
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => onRemove(meal),
                  child: MiniMealTile(meal: meal),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
