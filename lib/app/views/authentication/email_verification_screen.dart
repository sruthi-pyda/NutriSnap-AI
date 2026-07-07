import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/utils/snackbar_helper.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../services/email_auth_service.dart';
import '../../services/google_auth_wrapper.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({Key? key}) : super(key: key);

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool isEmailVerified = false;
  Timer? timer;
  bool canResendEmail = false;

  @override
  void initState() {
    super.initState();
    isEmailVerified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;

    if (!isEmailVerified) {
      EmailAuthService.sendEmailVerification();

      timer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => checkEmailVerified(),
      );

      // Allow resend after 60 seconds
      Future.delayed(const Duration(seconds: 60), () {
        if (mounted) {
          setState(() {
            canResendEmail = true;
          });
        }
      });
    }
  }

  Future<void> checkEmailVerified() async {
    bool verified = await EmailAuthService.isEmailVerified();

    if (verified) {
      setState(() {
        isEmailVerified = true;
      });

      SnackbarHelper.success("Email successfully verified");

      timer?.cancel();

      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Get.offAll(() => const GoogleAuthWrapper());
      }
    }
  }

  Future<void> resendVerificationEmail() async {
    try {
      await EmailAuthService.sendEmailVerification();
      setState(() {
        canResendEmail = false;
      });

      SnackbarHelper.success("Verification email sent");

      await Future.delayed(const Duration(seconds: 60));
      if (mounted) {
        setState(() {
          canResendEmail = true;
        });
      }
    } catch (e) {
      SnackbarHelper.error("Error: $e");
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = Responsive.getScreenHeight(context);

    final iconSize = Responsive.getResponsiveSize(context, 80, 100, 120);
    final titleSize = Responsive.getResponsiveSize(context, 24, 28, 32);
    final bodySize = Responsive.getResponsiveSize(context, 14, 16, 18);
    final horizontalPadding = Responsive.getResponsiveSize(context, 24, 40, 60);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: AppColors.primaryText),
          onPressed: () => FirebaseAuth.instance.signOut(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Email icon
                Container(
                  width: iconSize * 1.4,
                  height: iconSize * 1.4,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    CupertinoIcons.mail,
                    size: iconSize * 0.6,
                    color: AppColors.primaryText,
                  ),
                ),

                SizedBox(height: screenHeight * 0.04),

                // Title
                Text(
                  'Verify your email',
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                    fontFamily: 'SF Pro Display',
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                // Subtitle
                Text(
                  'We\'ve sent a verification link to',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: bodySize,
                    color: AppColors.secondaryText,
                    fontFamily: 'Inter',
                  ),
                ),

                const SizedBox(height: 8),

                // Email address
                Text(
                  FirebaseAuth.instance.currentUser?.email ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: bodySize,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                    fontFamily: 'Inter',
                  ),
                ),

                SizedBox(height: screenHeight * 0.05),

                // Loading indicator
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const CupertinoActivityIndicator(
                        radius: 14,
                        color: AppColors.primaryText,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Waiting for verification...',
                        style: TextStyle(
                          fontSize: bodySize - 1,
                          color: AppColors.secondaryText,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: screenHeight * 0.05),

                // Resend button
                SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: canResendEmail ? resendVerificationEmail : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canResendEmail
                          ? AppColors.primaryText
                          : AppColors.card,
                      foregroundColor: AppColors.background,
                      disabledBackgroundColor: AppColors.card,
                      disabledForegroundColor: AppColors.placeholderText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      canResendEmail ? 'Resend Verification Email' : 'Resend available in 60s',
                      style: TextStyle(
                        fontSize: bodySize,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                // Cancel button
                TextButton(
                  onPressed: () {
                    FirebaseAuth.instance.signOut();
                    Get.back();
                  },
                  child: Text(
                    'Cancel and go back',
                    style: TextStyle(
                      fontSize: bodySize,
                      color: AppColors.secondaryText,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.04),

                // Help text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.info_circle,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Check your spam folder if you don\'t see the email.',
                          style: TextStyle(
                            fontSize: bodySize - 2,
                            color: AppColors.secondaryText,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
