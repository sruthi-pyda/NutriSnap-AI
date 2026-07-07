import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/services/email_auth_service.dart';
import 'package:thalai/app/core/utils/snackbar_helper.dart';

class LoginController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;

  void togglePasswordVisible() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Only clear text, never dispose
  void clearFields() {
    emailController.clear(); // Just clears text, doesn't dispose
    passwordController.clear();
    isPasswordVisible.value = false;
  }

  Future<void> signIn(String email, String password) async {
    isLoading.value = true;

    try {
      final userCredential = await EmailAuthService.signInWithEmail(
        email: email,
        password: password,
      );

      if (userCredential != null && userCredential.user != null) {
        final user = userCredential.user!;

        if (!user.emailVerified) {
          SnackbarHelper.error(
            "Please verify your email before signing in. Check your inbox.",
          );
          await FirebaseAuth.instance.signOut();
          return;
        }

        // Clear fields BEFORE navigation
        clearFields();
        // AuthWrapper will handle navigation
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          SnackbarHelper.error(
            "No account found with this email. Please sign up first.",
          );
          break;
        case 'wrong-password':
          SnackbarHelper.error(
            "Incorrect password. Please try again.",
          );
          break;
        case 'invalid-credential':
          SnackbarHelper.error(
            "Invalid email or password. Please check and try again or sign up if you don't have an account.",
          );
          break;
        case 'invalid-email':
          SnackbarHelper.error(
            "Invalid email format. Please enter a valid email.",
          );
          break;
        case 'user-disabled':
          SnackbarHelper.error(
            "This account has been disabled. Contact support.",
          );
          break;
        case 'too-many-requests':
          SnackbarHelper.error(
            "Too many failed attempts. Please try again later.",
          );
          break;
        default:
          SnackbarHelper.error(
            "Login failed: ${e.message ?? 'Unknown error'}",
          );
      }
      debugPrint("Sign-in error: ${e.code} - ${e.message}");
    } catch (e) {
      SnackbarHelper.error("An unexpected error occurred: $e");
      debugPrint("Unexpected error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void signInWithOutlook() {
    SnackbarHelper.info('SSO coming soon');
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

