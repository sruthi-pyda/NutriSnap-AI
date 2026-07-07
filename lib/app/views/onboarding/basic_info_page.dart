import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/core/utils/custom_button_secondary.dart';
import 'package:thalai/app/core/utils/custom_text_field.dart';
import '../../controllers/onboarding_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_text.dart';
import '../../core/utils/custom_app_bar.dart';
import '../../core/utils/custom_button_primary.dart';
import 'gender_selection.dart';

class BasicInfoPage extends StatefulWidget {
  const BasicInfoPage({super.key});

  @override
  State<BasicInfoPage> createState() => _BasicInfoPageState();
}

class _BasicInfoPageState extends State<BasicInfoPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  late OnboardingController onboardingController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    onboardingController = Get.put(OnboardingController());
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _onContinue() {
    // Validate the form
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Store data in controller
      onboardingController.age.value = _ageController.text.trim();
      onboardingController.height.value = _heightController.text.trim();
      onboardingController.weight.value = _weightController.text.trim();

      // Navigate to next page
      // Get.to(() => const ActivityLevelPage()); // added gender page
      Get.to(() => const GenderSelectionPage());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _onBack() {
    Get.back();
  }

  String? _validateAge(String? val) {
    if (val == null || val.isEmpty) return 'Age required';
    final age = int.tryParse(val);
    if (age == null || age < 13 || age > 100) {
      return 'Enter age 13–100';
    }
    return null;
  }

  String? _validateHeight(String? val) {
    if (val == null || val.isEmpty) {
      return 'Height required';
    }
    final height = double.tryParse(val.replaceAll(',', '.'));
    if (height == null || height < 120 || height > 230) {
      return 'Enter height 120–230 cm';
    }
    return null;
  }

  String? _validateWeight(String? val) {
    if (val == null || val.isEmpty) {
      return 'Weight required';
    }
    final weight = double.tryParse(val.replaceAll(',', '.'));
    if (weight == null || weight < 30 || weight > 220) {
      return 'Enter weight 30–220 kg';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = Responsive.getScreenWidth(context);
    final maxWidth = screenWidth < 560 ? 420.0 : 560.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'THAL AI'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Responsive.getResponsiveSize(context, 14, 16, 16)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: Responsive.getResponsiveSize(context, 22, 24, 24)),
                    AppText.heading('Tell us about you'),
                    SizedBox(height: Responsive.getResponsiveSize(context, 6, 8, 8)),
                    AppText.subtitle('We\'ll personalize your nutrition insights'),
                    SizedBox(height: Responsive.getResponsiveSize(context, 28, 32, 32)),

                    // Age
                    CustomTextField(
                      label: 'Age',
                      hint: '30',
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      validator: _validateAge,
                    ),

                    SizedBox(height: Responsive.getResponsiveSize(context, 14, 16, 16)),

                    // Height
                    CustomTextField(
                      label: 'Height (cm)',
                      hint: '170',
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: _validateHeight,
                    ),

                    SizedBox(height: Responsive.getResponsiveSize(context, 14, 16, 16)),

                    // Weight
                    CustomTextField(
                      label: 'Weight (kg)',
                      hint: '70',
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: _validateWeight,
                    ),

                    SizedBox(height: Responsive.getResponsiveSize(context, 28, 24, 24)),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomButtonPrimary(
                          onPressed: _isSubmitting ? null : _onBack,
                          child: const Text('Back'),
                        ),
                        CustomButtonSecondary(
                          onPressed: _isSubmitting ? null : _onContinue,
                          child: _isSubmitting
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Text("Continue"),
                        ),
                      ],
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

