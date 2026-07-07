import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/views/custom_splash_screen.dart';
import '../controllers/onboarding_controller.dart';
import '../views/home/main_navigation_page.dart';
import '../views/onboarding/basic_info_page.dart';
import '../views/onboarding/hero_page.dart';

class GoogleAuthWrapper extends StatelessWidget {
  const GoogleAuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges().handleError((error) {
        debugPrint('Auth stream error: $error');
        return null;
      }),
      initialData: null,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // User is logged in
        if (snapshot.hasData && snapshot.data != null) {
          return FutureBuilder<bool>(
            future: Get.put(OnboardingController()).isOnboardingCompleted(),
            builder: (context, onboardingSnapshot) {
              // Still loading
              if (onboardingSnapshot.connectionState == ConnectionState.waiting) {
                // return const Scaffold(
                //   body: Center(child: CupertinoActivityIndicator()),
                // );
                return CustomSplashScreen();
              }

              // Onboarding completed - show home
              if (onboardingSnapshot.data == true) {
                return const MainNavigationPage();
              }

              // Onboarding not completed - show onboarding flow
              return const BasicInfoPage();
            },
          );
        }

        // User is logged out
        // return const LoginPage();
        return const HeroPage();
      },
    );
  }
}

