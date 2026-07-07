import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/utils/app_text.dart';
import 'package:thalai/app/core/utils/custom_app_bar.dart';
import 'package:thalai/app/core/utils/custom_button_primary.dart';
import 'package:thalai/app/core/utils/custom_button_secondary.dart';

import '../../controllers/onboarding_controller.dart';
import '../../core/constants/app_dimensions.dart';
import 'activity_level.dart';

enum Gender { male, female, other }

class GenderSelectionPage extends StatefulWidget {
  const GenderSelectionPage({super.key});

  @override
  State<GenderSelectionPage> createState() => _GenderSelectionPageState();
}

class _GenderSelectionPageState extends State<GenderSelectionPage>
    with SingleTickerProviderStateMixin {
  Gender? _selected;
  late OnboardingController onboardingController;
  bool _isSaving = false;

  final Map<Gender, String> _genderLabels = {
    Gender.male: 'Male',
    Gender.female: 'Female',
    Gender.other: 'Other',
  };

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    onboardingController = Get.find<OnboardingController>();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.25, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    if (_selected != null) {
      setState(() => _isSaving = true);

      try {
        onboardingController.gender.value = _selected
            .toString()
            .split('.')
            .last;

        // Navigate to next page (adjust route as needed)
        Get.to(() => const ActivityLevelPage());
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error saving gender: $e')));
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  void _onBack() {
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = Responsive.getScreenWidth(context);
    final maxWidth = screenWidth < 560 ? 420.0 : 560.0;

    return Scaffold(
      appBar: const CustomAppBar(title: "THAL AI"),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: EdgeInsets.all(
                    Responsive.getResponsiveSize(context, 14, 16, 16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          22,
                          24,
                          24,
                        ),
                      ),
                      // Header
                      AppText.heading('Gender'),
                      SizedBox(
                        height: Responsive.getResponsiveSize(context, 6, 8, 8),
                      ),
                      AppText.subtitle('Select your gender'),
                      SizedBox(
                        height: Responsive.getResponsiveSize(
                          context,
                          28,
                          32,
                          32,
                        ),
                      ),

                      // Centered Cards
                      Column(
                        children: Gender.values.map((gender) {
                          final isSelected = _selected == gender;
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: Responsive.getResponsiveSize(
                                context,
                                14,
                                16,
                                16,
                              ),
                            ),
                            child: Semantics(
                              label: '${_genderLabels[gender]}, radio button',
                              button: true,
                              child: InkWell(
                                onTap: () => setState(() => _selected = gender),
                                borderRadius: BorderRadius.circular(
                                  Responsive.getResponsiveSize(
                                    context,
                                    14,
                                    16,
                                    16,
                                  ),
                                ),
                                child: AnimatedScale(
                                  duration: const Duration(milliseconds: 110),
                                  scale: isSelected ? 1.0 : 0.98,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 110),
                                    height: Responsive.getResponsiveSize(
                                      context,
                                      58,
                                      68,
                                      72,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: Responsive.getResponsiveSize(
                                        context,
                                        12,
                                        16,
                                        16,
                                      ),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF161616),
                                      borderRadius: BorderRadius.circular(
                                        Responsive.getResponsiveSize(
                                          context,
                                          14,
                                          16,
                                          16,
                                        ),
                                      ),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.transparent
                                            : const Color(0xFF2B2B2B),
                                      ),
                                      boxShadow: isSelected
                                          ? [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(
                                            0.15,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                          : [],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _genderLabels[gender]!,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.black
                                                : Colors.white.withOpacity(0.9),
                                            fontSize:
                                            Responsive.getResponsiveSize(
                                              context,
                                              14,
                                              16,
                                              18,
                                            ),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle,
                                            color: Colors.black,
                                            size: Responsive.getResponsiveSize(
                                              context,
                                              20,
                                              24,
                                              28,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const Spacer(),

                      // Buttons row
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: Responsive.getResponsiveSize(
                            context,
                            20,
                            24,
                            28,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CustomButtonPrimary(
                              onPressed: _onBack,
                              child: const Text('Back'),
                            ),
                            CustomButtonSecondary(
                              onPressed: _isSaving ? null : () => _onContinue(),
                              child: _isSaving
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Text('Continue'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
