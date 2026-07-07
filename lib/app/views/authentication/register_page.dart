import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/core/constants/env.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/utils/app_text.dart';
import 'package:thalai/app/core/utils/custom_app_bar.dart';
import 'package:thalai/app/core/utils/custom_text_field.dart';
import 'package:thalai/app/controllers/register_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.put(RegisterController());

  bool _submitted = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  void _validateAndRegister() {
    setState(() => _submitted = true);

    final name = controller.nameController.text.trim();
    final email = controller.emailController.text.trim();
    final password = controller.passwordController.text.trim();
    final confirmPassword = controller.confirmPasswordController.text.trim();

    _nameError = _validateName(name);
    _emailError = _validateEmail(email);
    _passwordError = _validatePassword(password);
    _confirmPasswordError = _validateConfirmPassword(password, confirmPassword);

    if (_nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmPasswordError == null) {
      controller.register(name, email, password);
    } else {
      setState(() {}); // refresh error texts
    }
  }

  String? _validateName(String? val) {
    if (val == null || val.isEmpty) return 'Display name required';
    if (val.length < 2) return 'Name must be at least 2 characters';
    return null;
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

  String? _validateConfirmPassword(String password, String? confirmPassword) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Confirm password required';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _launchPrivacyPolicy() async {
    final uri = Uri.parse(Env.privacyPolicyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
            ).copyWith(top: 0),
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
                    AppText.heading('Create Account'),
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 4, 8, 12),
                    ),
                    AppText.subtitle(
                        'Sign up to start your health journey with us'),
                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 24, 32, 40),
                    ),

                    // Display Name Field
                    CustomTextField(
                      label: 'Display Name',
                      hint: 'Your Name',
                      controller: controller.nameController,
                      keyboardType: TextInputType.name,
                      validator: (_) => _submitted
                          ? _validateName(controller.nameController.text)
                          : null,
                    ),
                    if (_submitted && _nameError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _nameError!,
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 8, 16, 20),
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
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _emailError!,
                          style: const TextStyle(color: Colors.red, fontSize: 12),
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
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _passwordError!,
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 8, 16, 20),
                    ),

                    // Confirm Password Field
                    Obx(
                          () => CustomTextField(
                        label: 'Confirm Password',
                        hint: 'Re-enter your password',
                        controller: controller.confirmPasswordController,
                        isPassword: !controller.isConfirmPasswordVisible.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isConfirmPasswordVisible.value
                                ? CupertinoIcons.eye_slash
                                : CupertinoIcons.eye,
                            color: AppColors.primaryText,
                            size: 20,
                          ),
                          onPressed: controller.toggleConfirmPasswordVisible,
                        ),
                        validator: (_) => _submitted
                            ? _validateConfirmPassword(
                          controller.passwordController.text,
                          controller.confirmPasswordController.text,
                        )
                            : null,
                      ),
                    ),
                    if (_submitted && _confirmPasswordError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _confirmPasswordError!,
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Sign Up Button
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
                            : _validateAndRegister,
                        child: controller.isLoading.value
                            ? const CupertinoActivityIndicator()
                            : const Text('Sign Up'),
                      ),
                    ),

                    SizedBox(
                      height: Responsive.getResponsiveSize(context, 16, 24, 28),
                    ),

                    // Already have account
                    Center(
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: RichText(
                          text: const TextSpan(
                            text: 'Already have an account? ',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(
                                text: 'Sign In',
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
                            text: 'By signing up, you agree to our ',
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
