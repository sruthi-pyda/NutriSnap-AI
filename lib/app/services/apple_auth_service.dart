import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Apple Sign-In Service Class
class AppleSignInService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if Apple Sign-In is available on this device
  static Future<bool> isAvailable() async {
    return await SignInWithApple.isAvailable();
  }

  /// Generate a random nonce string for security
  static String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  /// Generate SHA256 hash of the nonce
  static String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Sign in with Apple
  static Future<UserCredential?> signInWithApple() async {
    try {
      // Generate nonce for security
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      // Request Apple credentials
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      // Validate that we have an identity token
      if (appleCredential.identityToken == null) {
        throw Exception('Apple Sign-In failed: No identity token received from Apple');
      }

      // Create OAuth credential for Firebase
      // Include accessToken (authorization code) as Firebase requires it for token verification
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      // Sign in to Firebase
      final UserCredential userCredential =
          await _auth.signInWithCredential(oauthCredential);
      final User? user = userCredential.user;

      if (user != null) {
        final userDoc =
            FirebaseFirestore.instance.collection('users').doc(user.uid);
        final docSnapshot = await userDoc.get();

        // Apple only provides name on first sign-in, so we must store it
        String? displayName;
        if (appleCredential.givenName != null ||
            appleCredential.familyName != null) {
          displayName =
              '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'
                  .trim();
        }

        if (!docSnapshot.exists) {
          // First time user - create document
          await userDoc.set({
            'uid': user.uid,
            'name': displayName ?? user.displayName ?? '',
            'email': appleCredential.email ?? user.email ?? '',
            'photoURL': user.photoURL ?? '',
            'provider': 'apple',
            'createdAt': FieldValue.serverTimestamp(),
          });

          // Update Firebase Auth display name if we got it from Apple
          if (displayName != null && displayName.isNotEmpty) {
            await user.updateDisplayName(displayName);
          }
        } else {
          // Existing user - update name if Apple provided it (rare, but possible)
          if (displayName != null && displayName.isNotEmpty) {
            final existingData = docSnapshot.data();
            if (existingData != null &&
                (existingData['name'] == null ||
                    existingData['name'].toString().isEmpty)) {
              await userDoc.update({'name': displayName});
              await user.updateDisplayName(displayName);
            }
          }
        }
      }

      return userCredential;
    } on SignInWithAppleAuthorizationException catch (e) {
      // User cancelled or other Apple-specific error
      if (e.code == AuthorizationErrorCode.canceled) {
        if (kDebugMode) {
          print('Apple Sign-In cancelled by user');
        }
        return null;
      }
      if (kDebugMode) {
        print('Apple Sign-In authorization error: ${e.code} - ${e.message}');
      }
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        print('Apple Sign-In error: $e');
      }
      rethrow;
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
      debugPrint("User signed out successfully");
    } catch (e) {
      if (kDebugMode) {
        print('Error signing out: $e');
      }
      rethrow;
    }
  }

  /// Get current user
  static User? getCurrentUser() {
    return _auth.currentUser;
  }
}
