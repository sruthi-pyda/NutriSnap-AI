import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/custom_button_primary.dart';
import '../../core/utils/custom_button_secondary.dart';
import '../../models/meal_model.dart';
import '../../controllers/meal_controller.dart';
import '../../controllers/nutrition_controller.dart';

class ThalAIMealBreakdownPage extends StatefulWidget {
  final String photoPath; // User's last photo path
  final VoidCallback onRetake;
  final VoidCallback onEdit;
  final VoidCallback onSaveMeal;

  const ThalAIMealBreakdownPage({
    super.key,
    required this.photoPath,
    required this.onRetake,
    required this.onEdit,
    required this.onSaveMeal,
  });

  @override
  State<ThalAIMealBreakdownPage> createState() => _ThalAIMealBreakdownPageState();
}

class _ThalAIMealBreakdownPageState extends State<ThalAIMealBreakdownPage> {

  bool _isSaving = false;

  void _showSavingOverlay() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      pageBuilder: (context, animation, secondaryAnimation) {
        return PopScope(
          canPop: false,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Saving Meal',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Adding to your nutrition log...',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(int calories) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: child,
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            margin: const EdgeInsets.symmetric(horizontal: 40),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF4CAF50),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Meal Saved!',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$calories kcal added to your daily log',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.normal,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Get.back();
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
                      'Done',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showErrorDialog(String error) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.7),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            margin: const EdgeInsets.symmetric(horizontal: 40),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB71C1C).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFEF5350),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Save Failed',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    decoration: TextDecoration.none,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.divider,
                      foregroundColor: AppColors.primaryText,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Try Again',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleSaveMeal() async {
    final MealController controller = Get.find();
    final meal = controller.mealOutput.value;

    if (meal == null) {
      _showErrorDialog('No meal data to save');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    _showSavingOverlay();

    try {
      await controller.saveMeal(meal, widget.photoPath);

      if (mounted) {
        Navigator.of(context).pop(); // Close saving overlay
        _showSuccessDialog(meal.totals.calories);
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close saving overlay
        _showErrorDialog('Failed to save meal. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = Responsive.getScreenWidth(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Obx(() {
        final MealController controller = Get.find();

        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (controller.errorMessage.isNotEmpty) {
          return Center(
              child: Text(controller.errorMessage.value,
                  style: const TextStyle(color: Colors.redAccent)));
        }
        final meal = controller.mealOutput.value;
        if (meal == null) {
          return const Center(
              child: Text("Loading...",
                  style: TextStyle(color: Colors.white70)));
        }
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: Responsive.getResponsiveSize(context, 280, 320, 360),
              pinned: true,
              floating: false,
              stretch: true,
              backgroundColor: const Color(0xFF121212), // Changed from transparent
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(widget.photoPath),
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: Responsive.getResponsiveSize(context, 20, 24, 28),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // _PillButton(
                          //   text: "Retake",
                          //   icon: Icons.camera_alt_outlined,
                          //   onTap: onRetake,
                          // ),
                          // SizedBox(width: Responsive.getResponsiveSize(context, 10, 12, 14)),
                          // _PillButton(
                          //   text: "Edit",
                          //   icon: Icons.edit_outlined,
                          //   onTap: onEdit,
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                SizedBox(height: Responsive.getResponsiveSize(context, 12, 16, 18)),
                Center(
                  child: Text(
                    '${meal.totals.calories} kcal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.getResponsiveSize(context, 36, 44, 48),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: Responsive.getResponsiveSize(context, 12, 16, 18)),
                _MacrosRow(totals: meal.totals),
                SizedBox(height: Responsive.getResponsiveSize(context, 18, 24, 28)),
                _DetectedItemsCard(
                  items: meal.items,
                  description: meal.description,
                  onViewDetails: () => _showDetailsSheet(context, meal.items),
                ),
                SizedBox(height: Responsive.getResponsiveSize(context, 18, 24, 28)),
                _TodayProgressCard(
                  mealController: controller,
                  nutritionController: Get.find<NutritionController>(),
                ),
                SizedBox(height: Responsive.getResponsiveSize(context, 18, 24, 28)),
                _SuggestionCard(text: meal.suggestion),
                if (meal.citations.isNotEmpty) ...[
                  SizedBox(height: Responsive.getResponsiveSize(context, 18, 24, 28)),
                  _CitationsCard(citations: meal.citations),
                ],
                SizedBox(height: Responsive.getResponsiveSize(context, 18, 24, 28)),
                const _DisclaimerCard(),
                SizedBox(height: Responsive.getResponsiveSize(context, 18, 24, 28)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.getResponsiveSize(context, 20, 24, 28)),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButtonPrimary(
                          onPressed: Get.back,
                          child: Text('Scan Another', style: TextStyle(fontSize: Responsive.getResponsiveSize(context, 14, 16, 18))),
                        ),
                      ),
                      SizedBox(width: Responsive.getResponsiveSize(context, 12, 16, 20)),
                      Expanded(
                        child: CustomButtonSecondary(
                          onPressed: _isSaving ? null : _handleSaveMeal,
                          child: Text('Save Meal', style: TextStyle(fontSize: Responsive.getResponsiveSize(context, 14, 16, 18))),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: Responsive.getResponsiveSize(context, 20, 24, 28)),
              ]),
            ),
          ],
        );
      }),
    );
  }

  void _showDetailsSheet(BuildContext context, List<MealItem> items) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161616),
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Analysis Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: items.length,
                itemBuilder: (_, idx) {
                  final item = items[idx];
                  return Card(
                    color: const Color(0xFF161616),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.all(10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${item.name} — ${item.grams}g",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "${item.calories} kcal",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _MacroValue(text: "${item.protein}g Protein", color: Colors.blueAccent),
                              const SizedBox(width: 12),
                              _MacroValue(text: "${item.carbs}g Carbs", color: Colors.greenAccent),
                              const SizedBox(width: 12),
                              _MacroValue(text: "${item.fats}g Fat", color: Colors.amber),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  const _PillButton({required this.text, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _MacrosRow extends StatelessWidget {
  final MealTotals totals;
  const _MacrosRow({required this.totals});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _MacroValue(text: "${totals.protein}g Protein", color: Colors.blueAccent),
        const SizedBox(width: 18),
        _MacroValue(text: "${totals.carbs}g Carbs", color: Colors.greenAccent),
        const SizedBox(width: 18),
        _MacroValue(text: "${totals.fats}g Fat", color: Colors.amber),
      ],
    );
  }
}

class _MacroValue extends StatelessWidget {
  final String text;
  final Color color;
  const _MacroValue({required this.text, required this.color});
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 16),
    );
  }
}

class _DetectedItemsCard extends StatelessWidget {
  final List<MealItem> items;
  final String description;
  final VoidCallback onViewDetails;
  const _DetectedItemsCard({required this.items, required this.description, required this.onViewDetails});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF161616),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Detected Items",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                TextButton(
                  onPressed: onViewDetails,
                  child: const Text("View Details", style: TextStyle(color: Colors.blueAccent)),
                ),
              ],
            ),
            if (description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  description,
                  style: const TextStyle(color: Colors.white54, fontSize: 15),
                ),
              ),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("${item.name}", style: const TextStyle(color: Colors.white)),
                  Text("${item.calories} kcal", style: const TextStyle(color: Colors.white70)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final String text;
  const _SuggestionCard({required this.text});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF161616),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
      ),
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  final MealController mealController;
  final NutritionController nutritionController;

  const _TodayProgressCard({
    required this.mealController,
    required this.nutritionController,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final targets = nutritionController.nutritionTargets.value;
      final consumed = mealController.todayTotalCalories.value.toInt();
      final dailyTarget = targets?.dailyCalories ?? 2500;
      final remaining = dailyTarget - consumed;
      final progress = consumed / dailyTarget;

      return Card(
        color: const Color(0xFF161616),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Today's Progress",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "$consumed / $dailyTarget kcal",
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  Text(
                    remaining > 0 ? "$remaining kcal left" : "${-remaining} kcal over",
                    style: TextStyle(
                      color: remaining > 0 ? Colors.white70 : Colors.redAccent,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.white12,
                  color: _getProgressColor(progress),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.7) {
      return const Color(0xFF4CAF50); // Green
    } else if (progress < 0.95) {
      return const Color(0xFFFFA726); // Amber
    } else {
      return const Color(0xFFEF5350); // Red
    }
  }
}

class _CitationsCard extends StatelessWidget {
  final List<Citation> citations;
  const _CitationsCard({required this.citations});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF161616),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sources',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            ...citations.map((citation) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: citation.url.isNotEmpty ? () => _openUrl(citation.url) : null,
                child: Row(
                  children: [
                    const Icon(
                      Icons.open_in_new,
                      color: Colors.blueAccent,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        citation.source,
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 14,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.blueAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2A2A2A),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: Colors.white.withValues(alpha: 0.7),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Nutritional values and insights are estimates for informational purposes only and are not intended as medical advice. This app does not diagnose or treat medical conditions.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
