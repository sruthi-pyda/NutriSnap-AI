import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../theme/app_colors.dart';
import '../../controllers/meal_controller.dart';

class MealAnalysisLoadingPage extends StatefulWidget {
  final Future<void> analysisFuture;
  final VoidCallback? onCancel;

  const MealAnalysisLoadingPage({
    super.key,
    required this.analysisFuture,
    this.onCancel,
  });

  @override
  State<MealAnalysisLoadingPage> createState() => _MealAnalysisLoadingPageState();
}

class _MealAnalysisLoadingPageState extends State<MealAnalysisLoadingPage> {
  final List<String> loadingTexts = [
    'Uploading photo...',
    'Identifying items...',
    'Calculating calories...',
    'Analyzing macros...',
    'Finishing up...'
  ];
  int _textIndex = 0;
  bool _isCancelled = false;
  bool _isComplete = false;

  @override
  void initState() {
    super.initState();
    _cycleTexts();
    widget.analysisFuture.whenComplete(() async {
      if (!mounted || _isCancelled) return;

      // Check if there was an error
      final mealController = Get.find<MealController>();
      final hasError = mealController.errorMessage.value.isNotEmpty;

      setState(() {
        _isComplete = true;
      });

      // Short delay for animation
      await Future.delayed(const Duration(milliseconds: 350));

      if (!mounted || _isCancelled) return;

      // Show error dialog if there was an error
      if (hasError) {
        _showErrorDialog(mealController.errorMessage.value);
      } else {
        Navigator.of(context).pop(true); // true indicates success
      }
    });
  }

  void _cycleTexts() async {
    for (int i = 0; i < loadingTexts.length - 1; i++) {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted || _isCancelled) return;
      setState(() => _textIndex = i + 1);
    }
  }

  void _handleCancel() {
    setState(() {
      _isCancelled = true;
    });
    widget.onCancel?.call();
    Navigator.of(context).pop(false); // false indicates cancelled
  }

  void _showErrorDialog(String errorMessage) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              CupertinoIcons.exclamationmark_triangle,
              color: Colors.orange,
              size: 24,
            ),
            const SizedBox(width: 12),
            const Text(
              'Analysis Failed',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          errorMessage,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 15,
            height: 1.4,
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(false); // Close loading page
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryText,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'OK',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Cancel button at top
              if (!_isComplete)
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextButton.icon(
                      onPressed: _handleCancel,
                      icon: const Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      label: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.card,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ),

              // Main content
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 1000),
                        child: Text(
                          loadingTexts[_textIndex],
                          key: ValueKey(_textIndex),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.placeholderText,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.4,
                          ),
                        ),
                        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                      ),
                      const SizedBox(height: 32),
                      Lottie.asset('assets/lottie/Food Carousel.json'),
                      const SizedBox(height: 40),
                      // Hint text for cancel
                      // if (!_isComplete)
                      //   Text(
                      //     'This won\'t use your daily scan credit',
                      //     style: TextStyle(
                      //       color: AppColors.placeholderText.withValues(alpha: 0.6),
                      //       fontSize: 13,
                      //     ),
                      //   ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
