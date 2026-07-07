import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/core/constants/env.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/utils/app_text.dart';
import 'package:thalai/app/core/utils/custom_app_bar.dart';
import 'package:thalai/app/core/utils/custom_text_field.dart';
import 'package:thalai/app/core/utils/snackbar_helper.dart';
import 'package:thalai/app/views/authentication/register_page.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/login_controller.dart';
import '../../services/apple_auth_service.dart';
import '../../services/google_auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;
  bool _isAppleLoading = false;
  late LoginController controller;

  void _navigateToRegister() {
    Get.to(() => const RegisterPage());
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final userCredential = await GoogleSignInService.signInWithGoogle();
      if (!mounted) return;
      if (userCredential != null) {
        // Navigate to the next page or show success message
        // Get.to(() => const BasicInfoPage());
        SnackbarHelper.success("Login Successful");
        debugPrint(
          'Google Sign-In successful: ${userCredential.user?.displayName}',
        );
        debugPrint('Google Sign-In successful: ${userCredential.user?.email}');
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint("Google Sign-In error: $e");
      SnackbarHelper.error("Something went wrong. Please try again.");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signInWithApple() async {
    setState(() {
      _isAppleLoading = true;
    });
    try {
      final userCredential = await AppleSignInService.signInWithApple();
      if (!mounted) return;
      if (userCredential != null) {
        SnackbarHelper.success("Login Successful");
        debugPrint(
          'Apple Sign-In successful: ${userCredential.user?.displayName}',
        );
        debugPrint('Apple Sign-In successful: ${userCredential.user?.email}');
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint("Apple Sign-In error: $e");
      SnackbarHelper.error("Something went wrong. Please try again.");
    } finally {
      if (mounted) {
        setState(() {
          _isAppleLoading = false;
        });
      }
    }
  }

  final _formKey = GlobalKey<FormState>();

  bool _submitted = false;
  String? _emailError;
  String? _passwordError;

  void _validateAndLogin() {
    setState(() => _submitted = true);

    final email = controller.emailController.text.trim();
    final password = controller.passwordController.text.trim();

    _emailError = _validateEmail(email);
    _passwordError = _validatePassword(password);

    if (_emailError == null && _passwordError == null) {
      controller.signIn(email, password);
    } else {
      setState(() {}); // refresh error texts
    }
  }

  String? _validateEmail(String? val) {
    if (val == null || val.isEmpty) return 'Email required';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(val)) {
      return 'Enter valid email';
    }
    return null;
  }

  String? _validatePassword(String? val) {
    if (val == null || val.isEmpty) return 'Password required';
    if (val.length < 6) return 'Minimum 6 characters';
    return null;
  }

  Future<void> _launchPrivacyPolicy() async {
    final uri = Uri.parse(Env.privacyPolicyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    // Initialize or get the controller HERE in initState
    if (!Get.isRegistered<LoginController>()) {
      controller = Get.put(LoginController());
    } else {
      controller = Get.find<LoginController>();
    }

    // Reset loading states when page loads
    controller.isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = Responsive.getResponsiveSize(context, 360, 560, 720);

    return Scaffold(
      appBar: const CustomAppBar(title: 'THAL AI'),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              Responsive.getResponsiveSize(context, 12, 16, 24),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 24, 40, 48),
                    ),
                    AppText.heading('Welcome Back'),
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 4, 8, 12),
                    ),
                    AppText.subtitle('Sign in to continue your health journey'),
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 24, 32, 40),
                    ),

                    // Email Field
                    CustomTextField(
                      label: 'Email',
                      hint: 'you@example.com',
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (_) => _submitted
                          ? _validateEmail(controller.emailController.text)
                          : null,
                    ),
                    if (_submitted && _emailError != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          _emailError!,
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 8, 16, 20),
                    ),

                    // Password Field
                    Obx(
                      () => CustomTextField(
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: controller.passwordController,
                        isPassword: !controller.isPasswordVisible.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isPasswordVisible.value
                                ? CupertinoIcons.eye_slash
                                : CupertinoIcons.eye,
                            color: AppColors.primaryText,
                            size: 20,
                          ),
                          onPressed: controller.togglePasswordVisible,
                        ),
                        validator: (_) => _submitted
                            ? _validatePassword(
                                controller.passwordController.text,
                              )
                            : null,
                      ),
                    ),
                    if (_submitted && _passwordError != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          _passwordError!,
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Sign In Button
                    Obx(
                      () => ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.background,
                          padding: EdgeInsets.symmetric(
                            vertical: Responsive.getResponsiveSize(
                              context,
                              10,
                              14,
                              16,
                            ),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.borderRadius,
                            ),
                          ),
                        ),
                        onPressed: controller.isLoading.value
                            ? null
                            : _validateAndLogin, // <-- Changed this
                        child: controller.isLoading.value
                            ? const CupertinoActivityIndicator(
                                color: Colors.white,
                              )
                            : const Text('Sign In'),
                      ),
                    ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Divider
                    Row(
                      children: [
                        Expanded(
                          child: Container(height: 1, color: AppColors.divider),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.getResponsiveSize(
                              context,
                              4,
                              8,
                              12,
                            ),
                          ),
                          child: const Text(
                            'OR',
                            style: TextStyle(color: AppColors.secondaryText),
                          ),
                        ),
                        Expanded(
                          child: Container(height: 1, color: AppColors.divider),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Google Sign-In
                    _isLoading
                        ? CupertinoActivityIndicator()
                        : ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B1B1B),
                              padding: EdgeInsets.symmetric(
                                vertical: Responsive.getResponsiveSize(
                                  context,
                                  10,
                                  14,
                                  16,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.borderRadius,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFF2B2B2B),
                                ),
                              ),
                            ),
                            onPressed: _signInWithGoogle,
                            icon: const FaIcon(
                              FontAwesomeIcons.google,
                              color: AppColors.accent,
                            ),
                            label: const Text('Sign in with Google'),
                          ),

                    // Apple Sign-In (iOS only)
                    if (Platform.isIOS) ...[
                      SizedBox(
                        height: Responsive.getResponsiveSize(context, 8, 12, 16),
                      ),
                      _isAppleLoading
                          ? const CupertinoActivityIndicator()
                          : SignInWithAppleButton(
                              style: SignInWithAppleButtonStyle.whiteOutlined,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.borderRadius,
                              ),
                              onPressed: _signInWithApple,
                            ),
                    ],

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Don't have account
                    Center(
                      child: GestureDetector(
                        onTap: _navigateToRegister,
                        child: RichText(
                          text: const TextSpan(
                            text: "Don't have an account? ",
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(
                                text: 'Sign Up',
                                style: TextStyle(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Privacy Policy
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.getResponsiveSize(
                            context,
                            8,
                            16,
                            24,
                          ),
                        ),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: 'By signing in, you agree to our ',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: Responsive.getResponsiveSize(
                                context,
                                11,
                                12,
                                13,
                              ),
                            ),
                            children: [
                              TextSpan(
                                text: 'Privacy Policy',
                                style: const TextStyle(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = _launchPrivacyPolicy,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
