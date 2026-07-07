import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thalai/app/core/constants/app_dimensions.dart';
import 'package:thalai/app/core/theme/app_colors.dart';
import 'package:thalai/app/core/utils/app_text.dart';
import 'package:thalai/app/core/utils/custom_app_bar.dart';
import '../../core/utils/meal_analysis_loading_page.dart';
import '../../controllers/meal_controller.dart';
import '../../controllers/nutrition_controller.dart';
import 'meal_breakdown_page.dart';

class ScanYourThaliPage extends StatefulWidget {
  const ScanYourThaliPage({super.key});

  @override
  State<ScanYourThaliPage> createState() => _ScanYourThaliPageState();
}

class _ScanYourThaliPageState extends State<ScanYourThaliPage>
    with TickerProviderStateMixin {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // GetX Controllers
  final mealController = Get.put(MealController());
  final nutritionController = Get.put(NutritionController());

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _circleController;
  late AnimationController _macroController;
  late AnimationController _mealsController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _circleAnimation;
  late Animation<double> _macroSlideAnimation;
  late Animation<double> _mealsSlideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimationSequence();
  }

  void _initializeAnimations() {
    // Fade controller for overall screen (0.5s)
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    // Circle animation controller (0.8s)
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _circleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _circleController, curve: Curves.easeOutCubic),
    );

    // Macro cards animation (slide up with bounce)
    _macroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _macroSlideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(parent: _macroController, curve: Curves.elasticOut),
    );

    // Recent meals animation
    _mealsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _mealsSlideAnimation = Tween<double>(
      begin: 30.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _mealsController, curve: Curves.easeOut));
  }

  void _startAnimationSequence() async {
    // Staggered animation sequence
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 0));
    _circleController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _macroController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _mealsController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _circleController.dispose();
    _macroController.dispose();
    _mealsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 75);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
      _uploadSelectedImage();
    }
  }

  Future<void> _uploadSelectedImage() async {
    if (_selectedImage == null) return;

    final Future<void> future = mealController.analyzeImage(_selectedImage!);
    final result = await Get.to<bool>(
      () => MealAnalysisLoadingPage(
        analysisFuture: future,
        onCancel: () {
          // Clear any partial analysis data when cancelled
          mealController.clearAnalysis();
        },
      ),
    );

    // Only navigate to breakdown if not cancelled and we have results
    if (result == true && mealController.mealOutput.value != null) {
      Get.to(
        () => ThalAIMealBreakdownPage(
          photoPath: _selectedImage!.path,
          onRetake: () => Get.back(),
          onEdit: () {},
          onSaveMeal: () async {
            // TODO: Save meal to history
            // await mealController.saveMeal(
            //   mealController.mealOutput.value!,
            //   _selectedImage!.path,
            // );
            Get.back();
          },
        ),
      );
    }
  }

  // Pull-to-refresh functionality
  Future<void> _onRefresh() async {
    try {
      // Refresh recent meals and nutrition data
      await Future.wait([
        mealController.loadRecentMeals(),
        nutritionController.fetchNutritionTargets(),
      ]);

      // Replay animations after refresh
      _circleController.reset();
      _circleController.forward();
    } catch (e) {
      debugPrint('Error refreshing data: $e');
    }
  }

  // TODO: Uncomment if image picker options are needed
  // void _showImagePickerOptions() {
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: const Color(0xFF161616),
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (context) => SafeArea(
  //       child: Wrap(
  //         children: [
  //           ListTile(
  //             leading: const Icon(CupertinoIcons.camera, color: Colors.white),
  //             title: const Text(
  //               'Take Photo',
  //               style: TextStyle(color: Colors.white),
  //             ),
  //             onTap: () {
  //               Navigator.pop(context);
  //               _pickImage(ImageSource.camera);
  //             },
  //           ),
  //           ListTile(
  //             leading: const Icon(CupertinoIcons.photo, color: Colors.white),
  //             title: const Text(
  //               'Upload Photo',
  //               style: TextStyle(color: Colors.white),
  //             ),
  //             onTap: () {
  //               Navigator.pop(context);
  //               _pickImage(ImageSource.gallery);
  //             },
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar(title: "THAL AI"),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            backgroundColor: const Color(0xFF161616),
            color: Colors.white,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.getResponsiveSize(context, 14, 16, 16),
                vertical: Responsive.getResponsiveSize(context, 14, 16, 16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  AppText.heading('Dashboard'),
                  SizedBox(
                    height: Responsive.getResponsiveSize(context, 8, 8, 8),
                  ),
                  AppText.subtitle('Track your nutrition journey'),
                  SizedBox(
                    height: Responsive.getResponsiveSize(context, 16, 20, 20),
                  ),

                  // Tab Navigation
                  _buildTabNavigation(),
                  SizedBox(
                    height: Responsive.getResponsiveSize(context, 20, 24, 24),
                  ),

                  // Circular Calorie Progress (animated)
                  AnimatedBuilder(
                    animation: _circleAnimation,
                    builder: (context, child) => _buildCalorieCircle(),
                  ),
                  SizedBox(
                    height: Responsive.getResponsiveSize(context, 24, 30, 30),
                  ),

                  // Macro Cards (animated slide up)
                  AnimatedBuilder(
                    animation: _macroSlideAnimation,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _macroSlideAnimation.value),
                      child: Opacity(
                        opacity: _macroController.value,
                        child: _buildMacroCards(),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: Responsive.getResponsiveSize(context, 24, 30, 30),
                  ),

                  // Recently Uploaded Meals (animated fade in from bottom)
                  AnimatedBuilder(
                    animation: _mealsSlideAnimation,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _mealsSlideAnimation.value),
                      child: Opacity(
                        opacity: _mealsController.value,
                        child: _buildRecentMeals(),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: Responsive.getResponsiveSize(context, 80, 80, 80),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== TAB NAVIGATION ====================
  Widget _buildTabNavigation() {
    return Obx(
      () => Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF161616),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(child: _buildTabButton('Today', 0)),
            Expanded(child: _buildTabButton('Yesterday', 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = mealController.selectedTab.value == index;
    return GestureDetector(
      onTap: () {
        mealController.switchTab(index);
        // Replay animations on tab switch
        _circleController.reset();
        _circleController.forward();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryText : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.background : Colors.white70,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  // ==================== CIRCULAR CALORIE PROGRESS ====================
  Widget _buildCalorieCircle() {
    return Obx(() {
      final targets = nutritionController.nutritionTargets.value;
      final consumed = mealController.todayTotalCalories.value;
      final target = targets?.dailyCalories.toDouble() ?? 2500;
      final remaining = target - consumed;
      final progress = (consumed / target).clamp(0.0, 1.2);
      // final progress = 0.9; // For demo purposes

      // Animated progress based on circle animation
      final animatedProgress = progress * _circleAnimation.value;

      return Center(
        child: SizedBox(
          width: 230,
          height: 230,
          child: CustomPaint(
            painter: CircularCaloriePainter(
              progress: animatedProgress,
              strokeWidth: 18,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.flame_fill,
                        color: _getProgressColor(progress),
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        remaining > 0 ? remaining.toInt().toString() : '0',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    remaining > 0 ? 'kcal left' : 'kcal over',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${consumed.toInt()} / ${target.toInt()} kcal',
                    style: TextStyle(color: Colors.white38, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.7) {
      return const Color(0xFF4CAF50); // Green - safe zone
    } else if (progress < 0.95) {
      return const Color(0xFFFFA726); // Amber - approaching limit
    } else {
      return const Color(0xFFEF5350); // Red - over limit
    }
  }

  // ==================== MACRO CARDS ====================
  Widget _buildMacroCards() {
    return Obx(() {
      final targets = nutritionController.nutritionTargets.value;
      final consumedProtein = mealController.todayProtein.value;
      final consumedCarbs = mealController.todayCarbs.value;
      final consumedFat = mealController.todayFat.value;

      final targetProtein = targets?.proteinGrams.toDouble() ?? 150;
      final targetCarbs = targets?.carbsGrams.toDouble() ?? 250;
      final targetFat = targets?.fatGrams.toDouble() ?? 70;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Macros Overview',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMacroCard(
                  'Protein',
                  consumedProtein,
                  targetProtein,
                  const Color(0xFF42A5F5),
                  CupertinoIcons.bolt_fill,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildMacroCard(
                  'Carbs',
                  consumedCarbs,
                  targetCarbs,
                  const Color(0xFFFF7043),
                  CupertinoIcons.flame_fill,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildMacroCard(
                  'Fat',
                  consumedFat,
                  targetFat,
                  const Color(0xFFFFCA28),
                  CupertinoIcons.drop_fill,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildMacroCard(
    String label,
    double consumed,
    double target,
    Color color,
    IconData icon,
  ) {
    final progress = (consumed / target).clamp(0.0, 1.0);
    final isOver = consumed > target;
    final isUnder = consumed < target * 0.8;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOver
              ? Colors.red.withOpacity(0.3)
              : isUnder
              ? Colors.orange.withOpacity(0.3)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            '${consumed.toInt()}g',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2),
          Text(
            'of ${target.toInt()}g',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              // value: 0.43, // For demo purposes
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== RECENT MEALS ====================
  // Widget _buildRecentMeals() {
  //   return Obx(() {
  //     final meals = mealController.recentMeals;
  //
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Text(
  //               'Recently Uploaded',
  //               style: TextStyle(
  //                 color: Colors.white,
  //                 fontSize: 18,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //             if (meals.isNotEmpty)
  //               TextButton(
  //                 onPressed: () {
  //                   // Navigate to full history
  //                 },
  //                 child: Text(
  //                   'See All',
  //                   style: TextStyle(color: AppColors.primaryText),
  //                 ),
  //               ),
  //           ],
  //         ),
  //         SizedBox(height: 12),
  //         if (meals.isEmpty)
  //           _buildEmptyMealsState()
  //         else
  //           ...meals.map((meal) => _buildMealCard(meal)).toList(),
  //       ],
  //     );
  //   });
  // }
  Widget _buildRecentMeals() {
    return Obx(() {
      final isLoading = mealController.isLoadingMeals.value;
      final meals = mealController.recentMeals;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recently Uploaded',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // TODO: Uncomment when See All feature is ready
              // if (meals.isNotEmpty)
              //   TextButton(
              //     onPressed: () {
              //       // Navigate to full history
              //       SnackbarHelper.info("Feature Coming Soon");
              //     },
              //     child: Text(
              //       'See All',
              //       style: TextStyle(color: AppColors.primaryText),
              //     ),
              //   ),
            ],
          ),
          SizedBox(height: 12),
          if (isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CupertinoActivityIndicator(color: Colors.white),
              ),
            )
          else if (meals.isEmpty)
            _buildEmptyMealsState()
          else
            ...meals.map((meal) => _buildMealCard(meal)),
        ],
      );
    });
  }

  Widget _buildEmptyMealsState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              CupertinoIcons.photo_on_rectangle,
              color: Colors.white24,
              size: 48,
            ),
            SizedBox(height: 12),
            Text(
              'No meals logged yet',
              style: TextStyle(color: Colors.white54, fontSize: 15),
            ),
            SizedBox(height: 6),
            Text(
              'Tap the button below to scan your first meal',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal) {
    // Extract data from the map
    final description = meal['description'] as String? ?? 'Meal';
    final totalCalories = meal['totalCalories'] as int? ?? 0;
    final date = meal['date'] as String? ?? '';
    final imagePath = meal['imagePath'] as String? ?? '';

    return Card(
      color: AppColors.card,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            imagePath,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 60,
                height: 60,
                color: AppColors.divider,
                child: Icon(Icons.restaurant, color: AppColors.secondaryText),
              );
            },
          ),
        ),
        title: Text(
          description,
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              '$totalCalories kcal',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
            ),
            if (date.isNotEmpty)
              Text(
                date,
                style: TextStyle(
                  color: AppColors.placeholderText,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.secondaryText),
        onTap: () {
          // Navigate to meal details if needed
          _showMealDetails(meal);
        },
      ),
    );
  }

  void _showMealDetails(Map<String, dynamic> meal) {
    // Show bottom sheet or navigate to details page
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        width: double.infinity,
        constraints: BoxConstraints(
          minHeight: 250,
        ),
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              meal['description'] ?? 'Meal Details',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Text(
              '${meal['totalCalories']} kcal',
              style: TextStyle(color: AppColors.primaryText, fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Protein: ${meal['totalProtein']}g',
              style: TextStyle(color: AppColors.secondaryText),
            ),
            Text(
              'Carbs: ${meal['totalCarbs']}g',
              style: TextStyle(color: AppColors.secondaryText),
            ),
            Text(
              'Fat: ${meal['totalFat']}g',
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }

  // TODO: Uncomment if needed
  // Widget _buildPlaceholderImage() {
  //   return Container(
  //     width: 70,
  //     height: 70,
  //     decoration: BoxDecoration(
  //       color: Colors.white10,
  //       borderRadius: BorderRadius.circular(10),
  //     ),
  //     child: Icon(CupertinoIcons.photo, color: Colors.white24, size: 30),
  //   );
  // }

  // String _getMealTimeLabel(DateTime timestamp) {
  //   final hour = timestamp.hour;
  //   if (hour < 11) return 'Breakfast';
  //   if (hour < 16) return 'Lunch';
  //   if (hour < 20) return 'Dinner';
  //   return 'Snack';
  // }
}

// ==================== CUSTOM PAINTER FOR CIRCULAR PROGRESS ====================
class CircularCaloriePainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  CircularCaloriePainter({required this.progress, this.strokeWidth = 16});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final backgroundPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc with color gradient
    final progressPaint = Paint()
      ..color = _getProgressColor(progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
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

  @override
  bool shouldRepaint(covariant CircularCaloriePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
