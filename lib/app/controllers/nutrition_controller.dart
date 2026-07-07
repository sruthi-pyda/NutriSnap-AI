import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/nutrition_targets.dart';
import '../services/nutrition_calculator_service.dart';

class NutritionController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Rx<NutritionTargets?> nutritionTargets = Rx<NutritionTargets?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNutritionTargets();
  }

  /// Fetch nutrition targets from Firestore
  // Future<void> fetchNutritionTargets() async {
  //   try {
  //     isLoading.value = true;
  //     final user = _auth.currentUser;
  //
  //     if (user == null) return;
  //
  //     final doc = await _firestore.collection('users').doc(user.uid).get();
  //
  //     if (doc.exists && doc.data() != null) {
  //       final data = doc.data()!;
  //
  //       // Check if nutrition data exists
  //       if (data.containsKey('dailyCalories')) {
  //         nutritionTargets.value = NutritionTargets.fromMap(data);
  //         debugPrint('Nutrition targets loaded successfully');
  //       } else {
  //         debugPrint('No nutrition targets found, recalculating...');
  //         await recalculateNutritionTargets();
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('Error fetching nutrition targets: $e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  Future<void> fetchNutritionTargets() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;

      if (user == null) {
        debugPrint('❌ No user logged in');
        return;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;

        debugPrint('✅ Firestore data fetched: $data'); // ADD THIS

        // Check if nutrition data exists
        if (data.containsKey('dailyCalories')) {
          nutritionTargets.value = NutritionTargets.fromMap(data);
          debugPrint('✅ Nutrition targets loaded: ${nutritionTargets.value?.dailyCalories}'); // ADD THIS
          debugPrint('✅ Protein: ${nutritionTargets.value?.proteinGrams}'); // ADD THIS
        } else {
          debugPrint('⚠️ No nutrition targets found, recalculating...');
          await recalculateNutritionTargets();
        }
      } else {
        debugPrint('❌ Document does not exist');
      }
    } catch (e) {
      debugPrint('❌ Error fetching nutrition targets: $e');
    } finally {
      isLoading.value = false;
    }
  }


  /// Recalculate nutrition targets (when profile is updated)
  Future<void> recalculateNutritionTargets() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;

      if (user == null) return;

      // Fetch current user data
      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists || doc.data() == null) return;

      final data = doc.data()!;

      // Validate required fields exist
      if (!data.containsKey('age') ||
          !data.containsKey('gender') ||
          !data.containsKey('weight') ||
          !data.containsKey('height') ||
          !data.containsKey('activityLevel') ||
          !data.containsKey('goal')) {
        debugPrint('Cannot recalculate: Missing required user data');
        return;
      }

      // Calculate new targets
      final targets = NutritionCalculatorService.calculateNutritionTargets(
        age: data['age'],
        gender: data['gender'],
        weight: (data['weight'] as num).toDouble(),
        height: (data['height'] as num).toDouble(),
        activityLevel: data['activityLevel'],
        goal: data['goal'],
      );

      // Save to Firestore
      await _firestore.collection('users').doc(user.uid).set(
        targets.toMap(),
        SetOptions(merge: true),
      );

      nutritionTargets.value = targets;
      debugPrint('Nutrition targets recalculated successfully');
    } catch (e) {
      debugPrint('Error recalculating nutrition targets: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
