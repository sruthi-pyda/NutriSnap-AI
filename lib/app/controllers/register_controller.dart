import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/services/email_auth_service.dart';
import 'package:thalai/app/core/utils/snackbar_helper.dart';

import '../views/authentication/email_verification_screen.dart';

class RegisterController extends GetxController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;

  void togglePasswordVisible() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisible() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> register(String name, String email, String password) async {
    isLoading.value = true;

    try {
      final userCredential = await EmailAuthService.registerUser(
        email: email,
        password: password,
        displayName: name,
      );

      if (userCredential != null) {
        SnackbarHelper.success(
          "Account created! Please verify your email.",
        );

        // Navigate to email verification screen
        Get.off(() => const EmailVerificationScreen());
      }
    } catch (e) {
      SnackbarHelper.error("Registration Failed: $e");
      debugPrint("Registration error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
