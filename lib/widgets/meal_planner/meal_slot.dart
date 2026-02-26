import 'package:flutter/material.dart';

enum MealSlot { breakfast, lunch, dinner }

String slotLabel(MealSlot slot) {
  switch (slot) {
    case MealSlot.breakfast:
      return 'DORUČAK';
    case MealSlot.lunch:
      return 'RUČAK';
    case MealSlot.dinner:
      return 'VEČERA';
  }
}

IconData slotIcon(MealSlot slot) {
  switch (slot) {
    case MealSlot.breakfast:
      return Icons.free_breakfast;
    case MealSlot.lunch:
      return Icons.lunch_dining;
    case MealSlot.dinner:
      return Icons.dinner_dining;
  }
}
