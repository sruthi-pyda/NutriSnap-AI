import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/nutrition_calculator_service.dart';

class OnboardingController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Form data
  final RxString age = ''.obs;
  final RxString height = ''.obs;
  final RxString weight = ''.obs;
  final RxString activityLevel = ''.obs;
  final RxString goal = ''.obs;
  final RxString dietPreference = ''.obs;
  final RxString gender = ''.obs;

  // Save all onboarding data to Firestore
  Future<void> saveOnboardingData() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'age': int.tryParse(age.value),
          'height': double.tryParse(height.value),
          'weight': double.tryParse(weight.value),
          'activityLevel': activityLevel.value,
          'goal': goal.value,
          'dietPreference': dietPreference.value,
          'gender': gender.value,
          'onboardingCompleted': true,
          'onboardingCompletedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        debugPrint('Onboarding data saved successfully');

        // Calculate and save nutrition targets
        await calculateAndSaveNutrition();
      }
    } catch (e) {
      debugPrint('Error saving onboarding data: $e');
      rethrow;
    }
  }

  // Check if user has completed onboarding
  Future<bool> isOnboardingCompleted() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        return doc.data()?['onboardingCompleted'] ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('Error checking onboarding status: $e');
      return false;
    }
  }

  // Calculate and save nutrition targets
  Future<void> calculateAndSaveNutrition() async {
    try {
      // Validate all required fields are present
      if (age.value.isEmpty ||
          height.value.isEmpty ||
          weight.value.isEmpty ||
          activityLevel.value.isEmpty ||
          goal.value.isEmpty ||
          gender.value.isEmpty) {
        debugPrint('Cannot calculate nutrition: Missing required fields');
        return;
      }

      final user = _auth.currentUser;
      if (user == null) return;

      // Safely parse numeric values
      final parsedAge = int.tryParse(age.value);
      final parsedWeight = double.tryParse(weight.value);
      final parsedHeight = double.tryParse(height.value);

      if (parsedAge == null || parsedWeight == null || parsedHeight == null) {
        debugPrint('Cannot calculate nutrition: Invalid numeric values');
        return;
      }

      // Calculate nutrition targets
      final targets = NutritionCalculatorService.calculateNutritionTargets(
        age: parsedAge,
        gender: gender.value,
        weight: parsedWeight,
        height: parsedHeight,
        activityLevel: activityLevel.value,
        goal: goal.value,
      );

      // Save to Firestore
      await _firestore.collection('users').doc(user.uid).set(
        targets.toMap(),
        SetOptions(merge: true),
      );

      debugPrint('Nutrition targets calculated and saved successfully');
    } catch (e) {
      debugPrint('Error calculating nutrition targets: $e');
      rethrow;
    }
  }


  void clearOnboardingData() {
    age.value = '';
    height.value = '';
    weight.value = '';
    activityLevel.value = '';
    goal.value = '';
    dietPreference.value = '';
    gender.value = '';
  }
}
