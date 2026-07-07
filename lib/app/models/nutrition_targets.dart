import 'package:cloud_firestore/cloud_firestore.dart';

class NutritionTargets {
  final double bmr;
  final double tdee;
  final int dailyCalories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final DateTime calculatedAt;

  NutritionTargets({
    required this.bmr,
    required this.tdee,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.calculatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'bmr': bmr,
      'tdee': tdee,
      'dailyCalories': dailyCalories,
      'proteinTarget': proteinGrams,
      'carbsTarget': carbsGrams,
      'fatTarget': fatGrams,
      'nutritionCalculatedAt': calculatedAt,
    };
  }

  factory NutritionTargets.fromMap(Map<String, dynamic> map) {
    return NutritionTargets(
      bmr: (map['bmr'] ?? 0).toDouble(),
      tdee: (map['tdee'] ?? 0).toDouble(),
      dailyCalories: map['dailyCalories'] ?? 0,
      proteinGrams: map['proteinTarget'] ?? 0,
      carbsGrams: map['carbsTarget'] ?? 0,
      fatGrams: map['fatTarget'] ?? 0,
      calculatedAt: (map['nutritionCalculatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
