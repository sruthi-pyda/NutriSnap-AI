import 'package:get_storage/get_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile_model.dart';

class ProfileStorageService {
  final GetStorage _storage = GetStorage();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _userProfileKey = 'user_profile';

  // Save profile to storage
  Future<void> saveProfile(UserProfile profile) async {
    try {
      await _storage.write(_userProfileKey, profile.toJson());
      debugPrint('✅ Profile saved to storage');
    } catch (e) {
      debugPrint('❌ Error saving profile: $e');
    }
  }

  // Get profile from storage
  UserProfile? getProfile() {
    try {
      final data = _storage.read(_userProfileKey);
      if (data != null) {
        return UserProfile.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error reading profile: $e');
      return null;
    }
  }

  // Fetch profile from Firestore and save to storage
  Future<UserProfile?> fetchAndSaveProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('❌ No user logged in');
        return null;
      }

      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        debugPrint('❌ User document not found');
        return null;
      }

      final data = userDoc.data() as Map<String, dynamic>;

      final profile = UserProfile(
        name: data['name'] ?? '',
        age: data['age'] ?? 0,
        gender: data['gender'] ?? '',
        weight: data['weight'] ?? 0,
        height: data['height'] ?? 0,
        activityLevel: data['activityLevel'] ?? '',
        dietPreference: data['dietPreference'] ?? '',
        goal: data['goal'] ?? '',
        targetWeight: data['targetWeight'],
      );

      // Save to storage
      await saveProfile(profile);
      debugPrint('✅ Profile fetched and saved');

      return profile;
    } catch (e) {
      debugPrint('❌ Error fetching profile: $e');
      return null;
    }
  }

  // Clear profile from storage (for logout)
  Future<void> clearProfile() async {
    await _storage.remove(_userProfileKey);
    debugPrint('✅ Profile cleared from storage');
  }

  // Check if profile exists in storage
  bool hasProfile() {
    return _storage.hasData(_userProfileKey);
  }
}
