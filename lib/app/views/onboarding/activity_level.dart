import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/utils/app_text.dart';
import 'package:thalai/app/core/utils/custom_app_bar.dart';
import 'package:thalai/app/core/utils/custom_button_primary.dart';
import 'package:thalai/app/core/utils/custom_button_secondary.dart';
import 'package:thalai/app/views/onboarding/your_goal.dart';

import '../../controllers/onboarding_controller.dart';
import '../../core/constants/app_dimensions.dart';

enum ActivityLevel { low, moderate, high }

class ActivityLevelPage extends StatefulWidget {
  const ActivityLevelPage({super.key});

  @override
  State<ActivityLevelPage> createState() => _ActivityLevelPageState();
}

class _ActivityLevelPageState extends State<ActivityLevelPage> {
  ActivityLevel? _selected;
  late OnboardingController onboardingController;

  @override
  void initState() {
    super.initState();
    // Initialize the controller - this is the key fix
    onboardingController = Get.find<OnboardingController>();
  }

  // Map enum to display text & subtitle
  final Map<ActivityLevel, Map<String, String>> _activityData = {
    ActivityLevel.low: {'title': 'Low', 'subtitle': '1–2 days/week'},
    ActivityLevel.moderate: {'title': 'Moderate', 'subtitle': '3–4 days/week'},
    ActivityLevel.high: {'title': 'High', 'subtitle': '5–7 days/week'},
  };

  void _onContinue() {
    if (_selected != null) {
      onboardingController.activityLevel.value = _selected.toString().split('.').last;
      Get.to(() => const YourGoalPage());
    }
  }

  void _onBack() {
    Get.back(); // navigate to /basic-info
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = Responsive.getScreenWidth(context);
    final maxWidth = screenWidth < 560 ? 420.0 : 560.0;

    return Scaffold(
      appBar: const CustomAppBar(title: "THAL AI"),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.all(Responsive.getResponsiveSize(context, 14, 16, 16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: Responsive.getResponsiveSize(context, 22, 24, 24)),
                  // Header
                  AppText.heading('Activity Level'),
                  SizedBox(height: Responsive.getResponsiveSize(context, 6, 8, 8)),
                  AppText.subtitle('How often do you exercise?'),
                  SizedBox(height: Responsive.getResponsiveSize(context, 28, 32, 32)),

                  // Cards
                  Column(
                    children: ActivityLevel.values.map((level) {
                      final isSelected = _selected == level;
                      return Padding(
                        padding: EdgeInsets.only(bottom: Responsive.getResponsiveSize(context, 14, 16, 16)),
                        child: Semantics(
                          label:
                          '${_activityData[level]!['title']} activity, ${_activityData[level]!['subtitle']}, radio button',
                          button: true,
                          child: InkWell(
                            onTap: () => setState(() => _selected = level),
                            borderRadius: BorderRadius.circular(Responsive.getResponsiveSize(context, 14, 16, 16)),
                            child: AnimatedScale(
                              duration: const Duration(milliseconds: 110),
                              scale: isSelected ? 1.0 : 0.98,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 110),
                                height: Responsive.getResponsiveSize(context, 66, 76, 80),
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.getResponsiveSize(context, 12, 16, 16),
                                  vertical: Responsive.getResponsiveSize(context, 10, 12, 12),
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF161616),
                                  borderRadius: BorderRadius.circular(Responsive.getResponsiveSize(context, 14, 16, 16)),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.transparent
                                        : const Color(0xFF2B2B2B),
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                      : [],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _activityData[level]!['title']!,
                                          style: TextStyle(
                                            color: isSelected ? Colors.black : Colors.white.withOpacity(0.9),
                                            fontSize: Responsive.getResponsiveSize(context, 14, 16, 18),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: Responsive.getResponsiveSize(context, 3, 4, 4)),
                                        Text(
                                          _activityData[level]!['subtitle']!,
                                          style: TextStyle(
                                            color: isSelected ? Colors.black : Colors.white.withOpacity(0.6),
                                            fontSize: Responsive.getResponsiveSize(context, 12, 14, 16),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (isSelected)
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.black,
                                        size: Responsive.getResponsiveSize(context, 20, 24, 28),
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
                    padding: EdgeInsets.only(bottom: Responsive.getResponsiveSize(context, 20, 24, 28)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomButtonPrimary(onPressed: _onBack, child: const Text('Back')),
                        CustomButtonSecondary(onPressed: () => _onContinue(), child: Text('Continue')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
