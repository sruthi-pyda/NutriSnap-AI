import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/meal_model.dart';
import '../services/image_upload_service.dart';
import '../views/ai_consent/ai_consent_dialog.dart';

class MealController extends GetxController {
  // ==================== SERVICES ====================
  final ImageUploadService _service = ImageUploadService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==================== MEAL ANALYSIS FIELDS ====================
  /// Observable meal result (null if not loaded yet)
  Rxn<MealOutput> mealOutput = Rxn<MealOutput>();

  /// Error message if something goes wrong
  RxString errorMessage = ''.obs;

  /// Loading state for spinner/UI
  RxBool isLoading = false.obs;

  /// For storing last uploaded image file (optional, can use for retake/edit flow)
  Rxn<File> uploadedImage = Rxn<File>();

  // ==================== RECENT MEALS FIELDS ====================
  /// Observable list for recent meals from Firestore
  final RxList<Map<String, dynamic>> recentMeals = <Map<String, dynamic>>[].obs;

  /// Loading state for meals list
  final RxBool isLoadingMeals = false.obs;

  // ==================== DASHBOARD FIELDS ====================
  /// Today's total calories
  final todayTotalCalories = 0.0.obs;

  /// Today's total protein
  final todayProtein = 0.0.obs;

  /// Today's total carbs
  final todayCarbs = 0.0.obs;

  /// Today's total fat
  final todayFat = 0.0.obs;

  /// Selected tab (0 = Today, 1 = Yesterday)
  final selectedTab = 0.obs;

  // FOR CALENDAR VIEW MEALS
  final selectedDateMeals = <Map<String, dynamic>>[].obs;
  final selectedCalendarDate = DateTime.now().obs;

  // ==================== LIFECYCLE ====================
  @override
  void onInit() {
    super.onInit();
    loadTodayData();
    loadRecentMeals();
    loadMealsForDate(DateTime.now());
  }

  // ==================== MEAL ANALYSIS METHODS ====================
  /// Upload image and fetch breakdown from API.
  Future<void> analyzeImage(File imageFile) async {
    // === AI DATA-SHARING CONSENT (Apple Guideline 5.1.1) ===
    // Must run before any data leaves the device.
    final consented = await AiConsentDialog.ensureConsent(AiFeature.mealScan);
    if (!consented) return;
    // === END CONSENT ===

    isLoading.value = true;
    errorMessage.value = '';
    uploadedImage.value = imageFile;

    try {
      final result = await _service.uploadImage(imageFile);

      if (result != null) {
        mealOutput.value = result;
        errorMessage.value = ''; // Success - clear any previous errors
      } else {
        errorMessage.value = 'Unable to analyze the meal. Please try again.';
        mealOutput.value = null;
      }
    } catch (e) {
      debugPrint('Error analyzing image: $e');
      // Set user-friendly error message
      errorMessage.value = e.toString();
      mealOutput.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Clear current meal analysis (used for retake flow)
  void clearAnalysis() {
    mealOutput.value = null;
    errorMessage.value = '';
    isLoading.value = false;
    uploadedImage.value = null;
  }

  /// Update meal with edited values (stub for future edit functionality)
  void updateEditedMeal(MealOutput updated) {
    mealOutput.value = updated;
  }

  /// Check if we have a meal analysis result
  bool get hasResult => mealOutput.value != null;

  // ==================== SAVE MEAL TO FIRESTORE ====================
  /// Save analyzed meal to Firestore under users/{userId}/meals
  Future<void> saveMeal(MealOutput meal, String imagePath) async {
    final user = _auth.currentUser;
    if (user == null) {
      errorMessage.value = 'User not authenticated';
      throw Exception('User not authenticated');
    }

    try {
      isLoading.value = true;

      // Copy image to permanent storage
      String permanentImagePath = '';
      if (imagePath.isNotEmpty) {
        permanentImagePath = await _saveImagePermanently(imagePath, user.uid);
      }

      // Prepare meal data for Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .add({
        'timestamp': FieldValue.serverTimestamp(),
        'date': DateTime.now().toIso8601String().split('T')[0], // YYYY-MM-DD format for calendar
        'createdAt': DateTime.now().toIso8601String(),
        'imagePath': permanentImagePath,
        'description': meal.description,
        'suggestion': meal.suggestion,
        'totalCalories': meal.totals.calories,
        'totalProtein': meal.totals.protein,
        'totalCarbs': meal.totals.carbs,
        'totalFat': meal.totals.fats,
        'items': meal.items.map((item) => {
          'name': item.name,
          'grams': item.grams,
          'calories': item.calories,
          'protein': item.protein,
          'carbs': item.carbs,
          'fats': item.fats,
        }).toList(),
      });

      // Reload dashboard data to reflect new meal
      await loadTodayData();

      // Refresh recent meals list
      await loadRecentMeals();

      isLoading.value = false;

      // Clear current analysis after successful save
      clearAnalysis();

    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Failed to save meal: $e';
      debugPrint('Error saving meal: $e');
      rethrow;
    }
  }

  /// Copy image from temporary location to app's permanent documents directory
  Future<String> _saveImagePermanently(String tempImagePath, String userId) async {
    try {
      final File tempFile = File(tempImagePath);
      if (!await tempFile.exists()) {
        debugPrint('Temp image file does not exist: $tempImagePath');
        return '';
      }

      // Get app's documents directory (persists across app restarts)
      final Directory appDir = await getApplicationDocumentsDirectory();

      // Create a meals directory for this user
      final Directory mealsDir = Directory('${appDir.path}/meals/$userId');
      if (!await mealsDir.exists()) {
        await mealsDir.create(recursive: true);
      }

      // Generate unique filename using timestamp
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String extension = path.extension(tempImagePath);
      final String newFileName = 'meal_$timestamp$extension';
      final String permanentPath = '${mealsDir.path}/$newFileName';

      // Copy the file to permanent location
      await tempFile.copy(permanentPath);

      debugPrint('Image saved permanently at: $permanentPath');
      return permanentPath;
    } catch (e) {
      debugPrint('Error saving image permanently: $e');
      return '';
    }
  }

  // ==================== LOAD RECENT MEALS ====================
  /// Load recent meals from Firestore (limit: 10 most recent)
  Future<void> loadRecentMeals() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      isLoadingMeals.value = true;

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .orderBy('timestamp', descending: true)
          .limit(4)
          .get();

      // Map Firestore documents to usable format
      recentMeals.value = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'description': data['description'] ?? '',
          'imagePath': data['imagePath'] ?? '',
          'totalCalories': data['totalCalories'] ?? 0,
          'totalProtein': data['totalProtein'] ?? 0,
          'totalCarbs': data['totalCarbs'] ?? 0,
          'totalFat': data['totalFat'] ?? 0,
          'timestamp': data['timestamp'],
          'date': data['date'] ?? '',
          'suggestion': data['suggestion'] ?? '',
          'items': data['items'] ?? [],
        };
      }).toList();

      isLoadingMeals.value = false;
    } catch (e) {
      debugPrint('Error loading recent meals: $e');
      isLoadingMeals.value = false;
    }
  }

  /// Get meals for a specific date (for calendar view)
  Future<List<Map<String, dynamic>>> getMealsByDate(String date) async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .where('date', isEqualTo: date)
      // Remove orderBy temporarily or create the index
      // .orderBy('timestamp', descending: true)
          .get();

      // Sort in Dart instead
      final meals = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'description': data['description'] ?? '',
          'imagePath': data['imagePath'] ?? '',
          'totalCalories': data['totalCalories'] ?? 0,
          'totalProtein': data['totalProtein'] ?? 0,
          'totalCarbs': data['totalCarbs'] ?? 0,
          'totalFat': data['totalFat'] ?? 0,
          'timestamp': data['timestamp'],
          'date': data['date'] ?? '',
          'suggestion': data['suggestion'] ?? '',
          'items': data['items'] ?? [],
        };
      }).toList();

      // Sort by timestamp in Dart
      meals.sort((a, b) {
        final aTime = a['timestamp'];
        final bTime = b['timestamp'];
        if (aTime == null || bTime == null) return 0;
        return bTime.compareTo(aTime); // descending
      });

      return meals;
    } catch (e) {
      debugPrint('Error loading meals by date: $e');
      return [];
    }
  }


  // ==================== DASHBOARD DATA METHODS ====================
  /// Load today's (or yesterday's) total macros from Firestore
  Future<void> loadTodayData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final DateTime startOfDay;
    final DateTime endOfDay;

    if (selectedTab.value == 0) {
      // Today
      startOfDay = DateTime(now.year, now.month, now.day);
      endOfDay = startOfDay.add(const Duration(days: 1));
    } else {
      // Yesterday
      startOfDay = DateTime(now.year, now.month, now.day - 1);
      endOfDay = startOfDay.add(const Duration(days: 1));
    }

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
          .where('timestamp', isLessThan: endOfDay)
          .get();

      double totalCals = 0;
      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFat = 0;

      // Sum up all meals for the selected day
      for (var doc in snapshot.docs) {
        final data = doc.data();
        totalCals += (data['totalCalories'] ?? 0).toDouble();
        totalProtein += (data['totalProtein'] ?? 0).toDouble();
        totalCarbs += (data['totalCarbs'] ?? 0).toDouble();
        totalFat += (data['totalFat'] ?? 0).toDouble();
      }

      todayTotalCalories.value = totalCals;
      todayProtein.value = totalProtein;
      todayCarbs.value = totalCarbs;
      todayFat.value = totalFat;
    } catch (e) {
      debugPrint('Error loading today data: $e');
      errorMessage.value = 'Failed to load today\'s data';
    }
  }

  /// Switch between Today/Yesterday tabs
  void switchTab(int index) {
    selectedTab.value = index;
    loadTodayData();
    loadRecentMeals();
  }

  /// Refresh dashboard data (for pull-to-refresh)
  Future<void> refreshData() async {
    await loadTodayData();
    await loadRecentMeals();
  }

  // Method to fetch and update meals for selected date
  Future<void> loadMealsForDate(DateTime date) async {
    isLoadingMeals.value = true;

    // Format date to match Firestore format "2025-12-10"
    final formattedDate = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    debugPrint("Loading meals for date: $formattedDate"); // Debug log

    selectedCalendarDate.value = date;
    selectedDateMeals.value = await getMealsByDate(formattedDate);

    debugPrint("Loaded ${selectedDateMeals.length} meals"); // Debug log

    isLoadingMeals.value = false;
  }


  // ==================== DELETE MEAL ====================
  /// Delete a meal by ID from Firestore
  Future<void> deleteMeal(String mealId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .doc(mealId)
          .delete();

      // Refresh data after deletion
      await loadTodayData();
      await loadRecentMeals();
    } catch (e) {
      errorMessage.value = 'Failed to delete meal: $e';
      debugPrint('Error deleting meal: $e');
    }
  }
}
