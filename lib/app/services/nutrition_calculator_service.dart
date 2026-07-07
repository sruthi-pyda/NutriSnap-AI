import 'package:flutter/material.dart';
import '../core/enums/user_enums.dart';
import '../models/nutrition_targets.dart';

class NutritionCalculatorService {
  /// Calculate BMR using Mifflin-St Jeor Equation
  static double calculateBMR({
    required int age,
    required Gender gender,
    required double weight, // in kg
    required double height, // in cm
  }) {
    double bmr;

    if (gender == Gender.male) {
      // Men: BMR = (10 × weight) + (6.25 × height) - (5 × age) + 5
      bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      // Women: BMR = (10 × weight) + (6.25 × height) - (5 × age) - 161
      bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }

    debugPrint('BMR Calculated: $bmr kcal/day');
    return bmr;
  }

  /// Calculate TDEE (Total Daily Energy Expenditure)
  static double calculateTDEE({
    required double bmr,
    required ActivityLevel activityLevel,
  }) {
    final tdee = bmr * activityLevel.multiplier;
    debugPrint('TDEE Calculated: $tdee kcal/day (Activity: ${activityLevel.name})');
    return tdee;
  }

  /// Calculate Daily Calorie Target based on goal
  static int calculateDailyCalories({
    required double tdee,
    required FitnessGoal goal,
    required Gender gender,
  }) {
    double calories = tdee + goal.calorieAdjustment;

    // Apply minimum calorie safety thresholds
    final minCalories = gender == Gender.male ? 1500 : 1200;

    if (calories < minCalories) {
      debugPrint('Warning: Calculated calories ($calories) below minimum. Setting to $minCalories');
      calories = minCalories.toDouble();
    }

    debugPrint('Daily Calories: ${calories.round()} kcal (Goal: ${goal.name})');
    return calories.round();
  }

  /// Calculate Macronutrient targets based on goal
  static Map<String, int> calculateMacros({
    required int dailyCalories,
    required FitnessGoal goal,
  }) {
    double proteinPercent, carbsPercent, fatPercent;

    switch (goal) {
      case FitnessGoal.lose:
      // Weight Loss: 40% Carbs / 30% Protein / 30% Fat
        carbsPercent = 0.40;
        proteinPercent = 0.30;
        fatPercent = 0.30;
        break;
      case FitnessGoal.maintain:
      // Maintenance: 45% Carbs / 25% Protein / 30% Fat
        carbsPercent = 0.45;
        proteinPercent = 0.25;
        fatPercent = 0.30;
        break;
      case FitnessGoal.gain:
      // Muscle Gain: 50% Carbs / 30% Protein / 20% Fat
        carbsPercent = 0.50;
        proteinPercent = 0.30;
        fatPercent = 0.20;
        break;
    }

    // Calculate grams (protein and carbs: 4 kcal/g, fat: 9 kcal/g)
    final proteinGrams = ((dailyCalories * proteinPercent) / 4).round();
    final carbsGrams = ((dailyCalories * carbsPercent) / 4).round();
    final fatGrams = ((dailyCalories * fatPercent) / 9).round();

    debugPrint('Macros - Protein: ${proteinGrams}g, Carbs: ${carbsGrams}g, Fat: ${fatGrams}g');

    return {
      'protein': proteinGrams,
      'carbs': carbsGrams,
      'fat': fatGrams,
    };
  }

  /// Complete calculation pipeline
  static NutritionTargets calculateNutritionTargets({
    required int age,
    required String gender,
    required double weight,
    required double height,
    required String activityLevel,
    required String goal,
  }) {
    // Convert strings to enums
    final genderEnum = Gender.fromString(gender);
    final activityEnum = ActivityLevel.fromString(activityLevel);
    final goalEnum = FitnessGoal.fromString(goal);

    // Step 1: Calculate BMR
    final bmr = calculateBMR(
      age: age,
      gender: genderEnum,
      weight: weight,
      height: height,
    );

    // Step 2: Calculate TDEE
    final tdee = calculateTDEE(
      bmr: bmr,
      activityLevel: activityEnum,
    );

    // Step 3: Calculate Daily Calories
    final dailyCalories = calculateDailyCalories(
      tdee: tdee,
      goal: goalEnum,
      gender: genderEnum,
    );

    // Step 4: Calculate Macros
    final macros = calculateMacros(
      dailyCalories: dailyCalories,
      goal: goalEnum,
    );

    return NutritionTargets(
      bmr: bmr,
      tdee: tdee,
      dailyCalories: dailyCalories,
      proteinGrams: macros['protein']!,
      carbsGrams: macros['carbs']!,
      fatGrams: macros['fat']!,
      calculatedAt: DateTime.now(),
    );
  }
}
