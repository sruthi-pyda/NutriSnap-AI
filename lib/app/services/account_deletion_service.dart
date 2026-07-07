import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../core/constants/env.dart';

/// Service for handling account deletion with re-authentication
class AccountDeletionService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  /// Generate a random nonce string for Apple Sign-In security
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

  /// Detect the authentication provider for the current user
  /// Returns: 'google.com', 'apple.com', 'password', or null
  static String? getAuthProvider() {
    final user = _auth.currentUser;
    if (user == null) return null;

    // Check providerData for the sign-in method
    for (final info in user.providerData) {
      if (info.providerId == 'google.com') return 'google.com';
      if (info.providerId == 'apple.com') return 'apple.com';
      if (info.providerId == 'password') return 'password';
    }

    return null;
  }

  /// Re-authenticate the user before deletion
  /// For email users, password is required
  /// For Google/Apple users, fresh credentials are obtained automatically
  static Future<void> reauthenticate({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No user is currently signed in.');
    }

    final provider = getAuthProvider();

    if (provider == 'google.com') {
      // Google re-authentication
      await _googleSignIn.initialize(
        serverClientId: Env.googleServerClientId,
      );
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      final authorizationClient = googleUser.authorizationClient;
      GoogleSignInClientAuthorization? authorization = await authorizationClient
          .authorizationForScopes(['email', 'profile']);
      final accessToken = authorization?.accessToken;

      if (accessToken == null) {
        final authorization2 = await authorizationClient.authorizationForScopes(
          ['email', 'profile'],
        );
        if (authorization2?.accessToken == null) {
          throw FirebaseAuthException(
            code: "error",
            message: "Failed to get access token",
          );
        }
        authorization = authorization2;
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: idToken,
      );

      await user.reauthenticateWithCredential(credential);
      if (kDebugMode) {
        print('Google re-authentication successful');
      }
    } else if (provider == 'apple.com') {
      // Apple re-authentication
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      if (appleCredential.identityToken == null) {
        throw Exception('Apple Sign-In failed: No identity token received');
      }

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      await user.reauthenticateWithCredential(oauthCredential);
      if (kDebugMode) {
        print('Apple re-authentication successful');
      }
    } else if (provider == 'password') {
      // Email/Password re-authentication
      if (password == null || password.isEmpty) {
        throw Exception('Password is required for email accounts.');
      }

      final email = user.email;
      if (email == null) {
        throw Exception('No email found for this account.');
      }

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      if (kDebugMode) {
        print('Email re-authentication successful');
      }
    } else {
      throw Exception('Unknown authentication provider.');
    }
  }

  /// Delete all user data and the Firebase Auth account
  /// This includes:
  /// 1. Batch-delete meals subcollection
  /// 2. Batch-delete dailyUsage subcollection
  /// 3. Delete main user document
  /// 4. Delete Firebase Auth account
  static Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No user is currently signed in.');
    }

    final uid = user.uid;
    final userRef = _firestore.collection('users').doc(uid);

    try {
      // Delete meals subcollection in batches
      await _deleteCollection(userRef.collection('meals'));
      if (kDebugMode) {
        print('Deleted meals subcollection');
      }

      // Delete dailyUsage subcollection in batches
      await _deleteCollection(userRef.collection('dailyUsage'));
      if (kDebugMode) {
        print('Deleted dailyUsage subcollection');
      }

      // Delete main user document
      await userRef.delete();
      if (kDebugMode) {
        print('Deleted user document');
      }

      // Delete Firebase Auth account
      await user.delete();
      if (kDebugMode) {
        print('Deleted Firebase Auth account');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting account: $e');
      }
      rethrow;
    }
  }

  /// Helper method to delete a Firestore collection in batches
  /// Deletes documents in chunks of 500 (Firestore batch limit)
  static Future<void> _deleteCollection(
    CollectionReference collection, {
    int batchSize = 500,
  }) async {
    try {
      QuerySnapshot snapshot = await collection.limit(batchSize).get();

      while (snapshot.docs.isNotEmpty) {
        WriteBatch batch = _firestore.batch();

        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }

        await batch.commit();
        if (kDebugMode) {
          print('Deleted batch of ${snapshot.docs.length} documents');
        }

        // Fetch next batch
        snapshot = await collection.limit(batchSize).get();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting collection: $e');
      }
      rethrow;
    }
  }
}
