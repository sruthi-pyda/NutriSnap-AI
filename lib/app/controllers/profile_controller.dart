import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/profile_storage_service.dart';
import 'nutrition_controller.dart';

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ProfileStorageService _profileStorage = ProfileStorageService();

  // Observable variables
  final RxString userName = 'User'.obs;
  final RxString userEmail = 'No email'.obs;
  final RxString profileImageUrl = ''.obs;

  // Onboarding data
  final RxString height = 'N/A'.obs;
  final RxString weight = 'N/A'.obs;
  final RxString age = 'N/A'.obs;
  final RxString dietPreference = 'N/A'.obs;
  final RxString activityLevel = 'N/A'.obs;
  final RxString goal = 'N/A'.obs;
  final RxString gender = 'N/A'.obs;

  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      isLoading.value = true;
      error.value = '';

      final user = _auth.currentUser;

      if (user != null) {
        // Load basic auth user data
        userName.value = user.displayName ?? 'User';
        userEmail.value = user.email ?? 'No email';
        profileImageUrl.value = user.photoURL ?? '';

        // Fetch onboarding data from Firestore
        final userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final data = userDoc.data() as Map<String, dynamic>;

          // Parse and format the data
          age.value = data['age']?.toString() ?? 'N/A';
          height.value = '${data['height']?.toString() ?? 'N/A'} cm';
          weight.value = '${data['weight']?.toString() ?? 'N/A'} kg';

          final rawGender = data['gender']?.toString() ?? 'N/A';
          gender.value = _formatGender(rawGender);

          // Format enum values
          final rawActivityLevel = data['activityLevel']?.toString() ?? 'N/A';
          activityLevel.value = _formatActivityLevel(rawActivityLevel);

          final rawGoal = data['goal']?.toString() ?? 'N/A';
          goal.value = _formatGoal(rawGoal);

          final rawDiet = data['dietPreference']?.toString() ?? 'N/A';
          dietPreference.value = _formatDietPreference(rawDiet);
        } else {
          error.value = 'User data not found';
        }
      }

      isLoading.value = false;
    } catch (e) {
      debugPrint('Error loading user data: $e');
      error.value = 'Error loading profile data';
      isLoading.value = false;
    }
  }

  // To update user profile cache
  Future<void> refreshProfileCache() async {
    await _profileStorage.fetchAndSaveProfile();
    debugPrint('✅ Profile cache refreshed');
  }

  String _formatActivityLevel(String rawActivityLevel) {
    if (rawActivityLevel.isEmpty || rawActivityLevel == 'N/A') {
      return 'N/A';
    }
    return '${rawActivityLevel[0].toUpperCase()}${rawActivityLevel.substring(1)}';
  }

  String _formatGoal(String rawGoal) {
    switch (rawGoal.toLowerCase()) {
      case 'lose':
        return 'Lose Weight';
      case 'maintain':
        return 'Maintain Weight';
      case 'gain':
        return 'Gain Weight';
      default:
        return 'N/A';
    }
  }

  String _formatDietPreference(String rawDiet) {
    switch (rawDiet.toLowerCase()) {
      case 'veg':
        return 'Veg';
      case 'nonveg':
        return 'Non-Veg';
      case 'eggetarian':
        return 'Eggetarian';
      default:
        return 'N/A';
    }
  }

  String _formatGender(String rawGender) {
    switch (rawGender.toLowerCase()) {
      case 'male':
        return 'Male';
      case 'female':
        return 'Female';
      case 'other':
        return 'Other';
      default:
        return 'N/A';
    }
  }

  Future<void> refreshData() async {
    await loadUserData();
  }

  /// Update user profile in Firestore and recalculate nutrition targets
  Future<bool> updateProfile({
    required int newAge,
    required String newGender,
    required double newWeight,
    required double newHeight,
    required String newActivityLevel,
    required String newDietPreference,
    required String newGoal,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final user = _auth.currentUser;
      if (user == null) {
        error.value = 'User not authenticated';
        return false;
      }

      // Update Firestore with new profile data
      await _firestore.collection('users').doc(user.uid).update({
        'age': newAge,
        'gender': newGender.toLowerCase(),
        'weight': newWeight,
        'height': newHeight,
        'activityLevel': newActivityLevel.toLowerCase(),
        'dietPreference': newDietPreference.toLowerCase(),
        'goal': newGoal.toLowerCase(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ Profile updated in Firestore');

      // Recalculate nutrition targets
      final nutritionController = Get.find<NutritionController>();
      await nutritionController.recalculateNutritionTargets();

      debugPrint('✅ Nutrition targets recalculated');

      // Refresh profile cache
      await refreshProfileCache();

      // Reload user data to update UI
      await loadUserData();

      isLoading.value = false;
      return true;
    } catch (e) {
      debugPrint('❌ Error updating profile: $e');
      error.value = 'Failed to update profile';
      isLoading.value = false;
      return false;
    }
  }

  /// Get raw profile data for editing (without formatting)
  Future<Map<String, dynamic>?> getRawProfileData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching raw profile: $e');
      return null;
    }
  }
}
